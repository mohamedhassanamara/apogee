import 'package:apogee/app/lock.dart';
import 'package:apogee/app/mission_service.dart';
import 'package:apogee/app/providers.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/features/settings/data_page.dart';
import 'package:apogee/platform/files.dart';
import 'package:apogee/server/addresses.dart';
import 'package:apogee/server/assets.dart';
import 'package:apogee/server/mission_server.dart';
import 'package:flutter/services.dart';
import 'package:apogee/app/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tutorial_kit.dart' show spy;
import 'ui_harness.dart';

class FakeGuard extends Guard {
  FakeGuard({this.ok = true});
  bool ok;
  int asked = 0;
  @override
  Future<bool> available() async => true;
  @override
  Future<bool> check(String reason) async {
    asked++;
    return ok;
  }
}

class FakeFiles extends FileGateway {
  final shared = <String, String>{};
  String? next;
  @override
  Future<bool> share(String name, String text, {Rect? from}) async {
    shared[name] = text;
    return true;
  }

  @override
  Future<String?> pickJson() async => next;
}

class NoAssets implements AssetSource {
  @override
  Future<Uint8List?> read(String path) async => null;
}

void main() {
  testWidgets('the welcome writes one plan, and every line of it is real', (t) async {
    final u = await UiHarness.start(t, onboarded: false, overrides: [noteGatewayProvider.overrideWithValue(spy)]);
    await u.tap(find.text('Let\'s start'));
    await u.tap(find.text('Pass my exams').last);
    await u.tap(find.text('Next'));
    await t.enterText(find.byType(TextField).first, 'List the topics');
    await u.settle(2);
    await t.enterText(find.byType(TextField).last, 'Kitchen table');
    await u.tap(find.text('Next'));
    await u.tap(find.text('I put it off'));
    await u.tap(find.text('Next'));
    // Under 13 cannot go on.
    await u.tap(find.text('Under 13'));
    expect(find.textContaining('not made for people under 13'), findsOneWidget);
    await u.tap(find.text('See my plan'));
    expect(find.text('Your plan'), findsNothing);
    await u.tap(find.text('13 to 17'));
    await u.tap(find.text('See my plan'));
    for (final x in ['Pass my exams', 'List the topics', 'Today  ·  15m  ·  Kitchen table', 'I put it off']) {
      expect(find.text(x), findsOneWidget, reason: x);
    }
    await u.tap(find.text('Start with my first step'));
    // The reminder in the plan is a promise, so it asks for what it needs, once.
    expect(find.text('Allow reminders?'), findsOneWidget);
    await u.tap(find.text('Continue'));
    // The first task is written down and chosen. One tap starts it, with the length promised for people who put things off.
    expect(find.text('List the topics'), findsOneWidget);
    expect(find.text('Finish one task'), findsOneWidget);
    final app = u.h.app, s = app.settings.current;
    final (goals, areas, tasks, sleep) = await u.real(
      () async =>
          (await app.store.list<Goal>(), await app.store.list<Area>(), await app.store.list<Task>(), await app.store.list<SleepPlan>()),
    );
    expect((goals.single.title, areas.length, tasks.single.focusDay), ('Pass my exams', 4, app.clock.today));
    expect((s.text('ageBand'), s.integer('focusMin')), ('teen', 10));
    expect(s.strings('tools'), isEmpty);
    expect(s.flag('morningBrief'), isTrue);
    expect(sleep.single.targetMin, greaterThanOrEqualTo(480));
    await u.tap(find.text('Start'));
    expect(find.text('15:00'), findsOneWidget);
    await u.tap(find.text('The task is finished'));
    await u.tap(find.text('Back to Today'));
    // Doing the step moves the set-up on.
    expect(find.text('Finish one task'), findsNothing);
    expect(find.text('Getting set up, step 2 of 6'), findsOneWidget);
    await u.go('/my-plan');
    expect(find.text('Kitchen table'), findsOneWidget);
    expect(find.text('Done. What is the next one?'), findsOneWidget);
    await u.end();
  });

  testWidgets('the welcome can be skipped with one answer', (t) async {
    final u = await UiHarness.start(t, onboarded: false);
    await u.tap(find.text('Skip'));
    await u.tap(find.text('18 or older'));
    await u.tap(find.text('Open Apogee'));
    expect(find.text('Write it down'), findsOneWidget);
    await u.end();
  });

  testWidgets('a tool is off until it is added, and turning it off keeps its data', (t) async {
    final u = await UiHarness.start(t, at: '/me');
    expect(find.text('Reading'), findsNothing);
    await u.tap(find.text('Add a tool'));
    await u.tap(find.text('Reading'));
    await u.tap(find.text('Add Reading'));
    expect(find.text('No books yet'), findsOneWidget);
    await u.run('book.create', {
      'data': {'title': 'Dune', 'totalPages': 400},
    });
    await u.run('tool.set', {'tool': 'reading', 'on': false});
    expect(u.h.app.settings.current.strings('tools'), isEmpty);
    expect((await u.real(() => u.h.app.store.list<Book>())).single.title, 'Dune');
    await u.end();
  });

  testWidgets('a fourth tool asks kindly first', (t) async {
    final u = await UiHarness.start(t);
    for (final k in ['habits', 'sleep', 'reading']) {
      await u.run('tool.set', {'tool': k, 'on': true});
    }
    await u.go('/tool/sport');
    await u.tap(find.text('Add Sport'));
    expect(find.text('Are your first tools working for you?'), findsOneWidget);
    await u.tap(find.text('Cancel'));
    expect(u.h.app.settings.current.strings('tools'), hasLength(3));
    await u.end();
  });

  testWidgets('Mission Control starts after the notice, asks on the phone and stops', (t) async {
    late MissionServer server;
    final u = await UiHarness.start(
      t,
      overrides: [
        missionServerProvider.overrideWith((ref) {
          server = MissionServer(
            app: ref.watch(appProvider),
            assets: NoAssets(),
            findAddresses: () async => const [
              LocalAddress('192.168.1.23', 'en0', NetworkKind.wifi),
              LocalAddress('172.20.10.1', 'bridge100', NetworkKind.hotspot),
            ],
          );
          return server;
        }),
      ],
    );
    await u.real(() => u.h.app.settings.set('serverPort', 19400));
    await u.go('/me');
    await u.tap(find.text('Use Apogee on your laptop'));
    await u.tap(find.text('Turn on Mission Control'));
    expect(find.text('Use this on networks you trust'), findsOneWidget);
    await u.tap(find.text('I understand'));
    await u.settle(8);
    expect(find.text('Mission Control is on'), findsWidgets);
    expect(find.textContaining('192.168.1.23'), findsOneWidget);
    await u.tap(find.text('Hotspot'));
    expect(find.textContaining('172.20.10.1'), findsOneWidget);
    // A request opens the question wherever the user is.
    await u.back();
    final p = server.askPairing('192.168.1.50', 'Mozilla/5.0 (Macintosh) Safari/605')!;
    await u.settle();
    expect(find.text('Is this your laptop?'), findsOneWidget);
    expect(find.textContaining(p.code.substring(0, 3)), findsOneWidget);
    await u.tap(find.text('Trust this browser'));
    expect(find.text('Is this your laptop?'), findsNothing);
    expect(find.textContaining('Trusted'), findsOneWidget);
    await t.pump(const Duration(seconds: 41));
    await u.settle(6);
    expect(find.bySemanticsLabel('Mission Control is on. Tap to wake the screen.'), findsOneWidget);
    await t.tapAt(const Offset(200, 400));
    await u.settle();
    await u.tap(find.text('Turn off Mission Control'));
    await u.settle(8);
    expect(server.state.status, MissionStatus.off);
    expect(find.text('Trusted browsers'), findsOneWidget);
    await u.tap(find.byIcon(LucideIcons.x));
    await u.tap(find.text('Remove'));
    expect(await u.real(() => u.h.app.store.list<PairedBrowser>()), isEmpty);
    await u.end();
  }, timeout: const Timeout(Duration(seconds: 60)));

  testWidgets('export, delete everything, restore', (t) async {
    final files = FakeFiles();
    final u = await UiHarness.start(t, overrides: [filesProvider.overrideWithValue(files)]);
    await u.run('task.create', {
      'data': {'title': 'Water the plants'},
    });
    await u.go('/data');
    await u.tap(find.text('Save a full backup'));
    final backup = files.shared.entries.single;
    expect(backup.key, endsWith('.json'));
    expect(find.text('Last saved: Today'), findsOneWidget);
    await u.tap(find.text('Tasks as a table'));
    expect(files.shared.values.last, contains('Water the plants'));
    await u.tap(find.text('Delete everything'));
    await u.tap(find.text('Delete everything').last);
    await u.tap(find.text('Yes, delete everything'));
    await u.settle(8);
    expect(find.text('Get the important things done'), findsOneWidget);
    expect(await u.real(() => u.h.app.store.list<Task>(deleted: true)), isEmpty);
    files.next = '{"not": "a backup"}';
    await u.tap(find.text('I have a backup'));
    await u.tap(find.text('Replace everything'));
    expect(find.text('I have a backup'), findsOneWidget, reason: 'a wrong file changes nothing');
    toastClear();
    await u.settle(2);
    files.next = backup.value;
    await u.tap(find.text('I have a backup'));
    await u.tap(find.text('Replace everything'));
    expect(find.text('Choose your 3'), findsWidgets);
    expect((await u.real(() => u.h.app.store.list<Task>())).single.title, 'Water the plants');
    await u.end();
  });

  testWidgets('the lock covers the app, and a refusal keeps it closed', (t) async {
    final guard = FakeGuard();
    final u = await UiHarness.start(t, overrides: [guardProvider.overrideWithValue(guard)]);
    await u.go('/settings');
    await u.tap(find.text('Lock with Face ID'));
    expect(guard.asked, 1);
    guard.ok = false;
    void life(AppLifecycleState s) => t.binding.handleAppLifecycleStateChanged(s);
    life(AppLifecycleState.inactive);
    await t.pump();
    expect(find.text('Apogee'), findsOneWidget);
    expect(find.text('Unlock'), findsNothing);
    life(AppLifecycleState.resumed);
    await t.pump();
    expect(guard.asked, 1, reason: 'a glance at the control centre does not lock');
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      life(s);
    }
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      life(s);
    }
    await u.settle();
    expect(find.text('Unlock'), findsOneWidget);
    guard.ok = true;
    await u.tap(find.text('Unlock'));
    expect(find.text('Unlock'), findsNothing);
    await u.end();
  });

  testWidgets('the Weekly Reset keeps drafts, pays once and shows up under insights', (t) async {
    final u = await UiHarness.start(t, demo: true, at: '/review');
    expect(find.text('Your week'), findsOneWidget);
    await u.seek(find.text('Where your time went'));
    await u.tap(find.text('Continue'));
    await t.enterText(find.byType(TextField), 'Three calm mornings');
    await u.tap(find.text('Continue'));
    await u.tap(find.text('Too many plans'));
    await u.tap(find.text('Continue'));
    await t.enterText(find.byType(TextField), 'Phone in the kitchen');
    await u.tap(find.text('Continue'));
    await u.tap(find.text('Finish the Reset'));
    final r = (await u.real(() => u.h.app.store.list<Review>(order: 'week_start DESC'))).first;
    // The demo week already had a draft, and the tapped idea joins it.
    expect((r.wins, r.change), ('Three calm mornings', 'Phone in the kitchen'));
    expect(r.misses, endsWith('\nToo many plans'));
    expect(r.completedAt, isNotNull);
    await u.go('/insights');
    await u.seek(find.text('Past Weekly Resets'));
    expect(find.text('Phone in the kitchen'), findsOneWidget);
    await u.end();
  });

  testWidgets('archived and deleted things come back', (t) async {
    final u = await UiHarness.start(t);
    final id = await u.real(() => u.h.make('habit.create', {'title': 'Floss'}));
    final task = await u.real(() => u.h.make('task.create', {'title': 'Old idea'}));
    await u.run('habit.archive', {'id': id});
    await u.run('entity.delete', {'type': 'task', 'id': task});
    await u.go('/archive');
    await u.tap(find.text('Bring back'));
    expect(find.text('Nothing archived yet'), findsOneWidget);
    await u.tap(find.text('Trash'));
    await u.tap(find.text('Restore'));
    expect(find.text('The trash is empty'), findsOneWidget);
    expect((await u.real(() => u.h.app.store.list<Task>())).single.title, 'Old idea');
    await u.end();
  });

  testWidgets('seven low mornings bring one kind suggestion', (t) async {
    final u = await UiHarness.start(t);
    for (var i = 0; i < 7; i++) {
      await u.real(() => u.h.run('checkin.morning', {'energy': 2}));
      if (i < 6) u.h.forward(days: 1);
    }
    await u.restart();
    await u.go('/choose');
    await u.tap(find.text('Make it an easy day'));
    expect(find.text('A lighter week is a good plan'), findsOneWidget);
    await u.tap(find.text('Close'));
    expect(find.text('A lighter week is a good plan'), findsNothing);
    await u.end();
  });
}
