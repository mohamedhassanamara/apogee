import 'package:apogee/app/lock.dart';
import 'package:apogee/app/mission_service.dart';
import 'package:apogee/app/providers.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:apogee/features/settings/data_page.dart';
import 'package:apogee/platform/files.dart';
import 'package:apogee/server/addresses.dart';
import 'package:apogee/server/assets.dart';
import 'package:apogee/server/mission_server.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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
  testWidgets('the welcome builds a real tomorrow, and going back leaves no doubles', (t) async {
    final u = await UiHarness.start(t, onboarded: false);
    expect(find.text('What do you want to change?'), findsOneWidget);
    await u.tap(find.text('Move more'));
    await u.tap(find.text('Continue'));
    await u.tap(find.text('Continue'));
    await u.tap(find.text('Run 5 km without stopping'));
    await t.enterText(find.byType(TextField).last, 'Buy running shoes');
    await u.tap(find.text('Work out'));
    await u.tap(find.text('Continue'));
    // Under 13 cannot go on.
    await u.tap(find.text('Under 13'));
    expect(find.textContaining('not made for people under 13'), findsOneWidget);
    await u.tap(find.text('Show me tomorrow'));
    expect(find.text('This is your tomorrow'), findsNothing);
    await u.tap(find.text('13 to 17'));
    await u.tap(find.text('Show me tomorrow'));
    expect(find.text('This is your tomorrow'), findsOneWidget);
    expect(find.text('Calm morning'), findsOneWidget);
    await u.seek(find.text('Buy running shoes'));
    expect(find.text('Buy running shoes'), findsOneWidget);
    await u.tap(find.bySemanticsLabel('Back'));
    await u.tap(find.text('Show me tomorrow'));
    final app = u.h.app;
    final (habits, goals, routines, areas, tasks) = await u.real(
      () async => (
        await app.store.list<Habit>(),
        await app.store.list<Goal>(),
        await app.store.list<Routine>(),
        await app.store.list<Area>(),
        await app.store.list<Task>(),
      ),
    );
    expect((habits.length, goals.length, routines.length, areas.length, tasks.length), (1, 1, 2, 4, 1));
    expect(tasks.single.scheduledDay, Day.add(app.clock.today, 1));
    final plan = await u.real(() => app.store.list<SleepPlan>());
    expect(plan.single.targetMin, greaterThanOrEqualTo(480));
    await u.tap(find.text('Start'));
    expect(find.text('Priorities'), findsOneWidget);
    expect(app.settings.current.text('ageBand'), 'teen');
    // Every module is on the Me deck from the first day.
    await u.go('/me');
    for (final name in ['Learn', 'Sleep', 'Reading', 'Sport', 'Screen time', 'Work', 'Weekly review', 'Insights']) {
      await u.seek(find.text(name));
      expect(find.text(name), findsWidgets, reason: name);
    }
    await u.end();
  });

  testWidgets('the welcome can be skipped with one answer', (t) async {
    final u = await UiHarness.start(t, onboarded: false);
    await u.tap(find.text('Skip'));
    await u.tap(find.text('18 or older'));
    await u.tap(find.text('Start'));
    await u.tap(find.text('Start'));
    expect(find.text('Priorities'), findsOneWidget);
    await u.end();
  });

  testWidgets('Today offers one practice a day, in order', (t) async {
    final u = await UiHarness.start(t, offers: true);
    expect(find.text('Your first flight'), findsOneWidget);
    await u.tap(find.text('Not now'));
    expect(find.text('Your first flight'), findsNothing);
    expect(find.textContaining('Practice 2 of'), findsNothing, reason: 'Only one a day');
    u.h.forward(days: 1);
    await u.run('day.roll');
    await u.restart();
    expect(find.text('Read the Today screen'), findsOneWidget);
    expect(find.text('Your first flight'), findsNothing);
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
    await u.tap(find.text('Mission Control'));
    await u.tap(find.text('Launch Mission Control'));
    expect(find.text('Use this on networks you trust'), findsOneWidget);
    await u.tap(find.text('I understand'));
    await u.settle(8);
    expect(find.text('Mission Control active'), findsWidgets);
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
    expect(find.bySemanticsLabel('Mission Control active. Tap to wake the screen.'), findsOneWidget);
    await t.tapAt(const Offset(200, 400));
    await u.settle();
    await u.tap(find.text('End Mission Control'));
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
    expect(find.text('What do you want to change?'), findsOneWidget);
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
    expect(find.text('Priorities'), findsOneWidget);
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

  testWidgets('weekly review keeps drafts, pays once and shows up under insights', (t) async {
    final u = await UiHarness.start(t, demo: true, at: '/review');
    expect(find.text('Your week'), findsOneWidget);
    await u.seek(find.text('Time by area'));
    await u.tap(find.text('Continue'));
    await t.enterText(find.byType(TextField), 'Three calm mornings');
    await u.tap(find.text('Continue'));
    await u.tap(find.text('Too many plans'));
    await u.tap(find.text('Continue'));
    await t.enterText(find.byType(TextField), 'Phone in the kitchen');
    await u.tap(find.text('Continue'));
    await u.tap(find.text('Finish review'));
    final r = (await u.real(() => u.h.app.store.list<Review>(order: 'week_start DESC'))).first;
    // The demo week already had a draft, and the tapped idea joins it.
    expect((r.wins, r.change), ('Three calm mornings', 'Phone in the kitchen'));
    expect(r.misses, endsWith('\nToo many plans'));
    expect(r.completedAt, isNotNull);
    await u.go('/insights');
    await u.seek(find.text('Past reviews'));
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
    expect(find.text('A lighter week is a good plan'), findsOneWidget);
    await u.tap(find.text('Close'));
    expect(find.text('A lighter week is a good plan'), findsNothing);
    await u.end();
  });
}
