import 'package:apogee/app/services.dart';
import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/platform/notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

class FakeNotes implements NoteGateway {
  FakeNotes({this.grant = true});
  bool grant;
  var asked = 0;
  List<ScheduledNote> pending = const [];
  @override
  Future<bool?> allowed() async => grant;
  @override
  Future<void> init(void Function(String payload, String? action) onOpen) async {}
  @override
  Future<bool> request() async {
    asked++;
    return grant;
  }

  @override
  Future<void> replaceAll(List<ScheduledNote> notes) async => pending = notes;
  @override
  Future<void> add(ScheduledNote note) async => pending = [...pending, note];
}

void main() {
  testWidgets('log a night, start a slow shift, and stop it', (t) async {
    final u = await UiHarness.start(t, at: '/sleep');
    await u.tap(find.text('Log a night'));
    await u.tap(find.text('Good'));
    await u.tap(find.text('Save night'));
    final logs = await t.runAsync(() => u.h.app.store.list<SleepLog>());
    expect(logs!.single.quality, 4);
    expect(logs.single.asleepMin, 480);
    await u.run('sleep.shift', {'toMin': 360});
    expect(find.text('Shifting to 06:00'), findsOneWidget);
    await u.tap(find.text('Stop here'));
    expect(find.text('Shifting to 06:00'), findsNothing);
    await u.end();
  });

  testWidgets('the alarm asks for permission, explains the fallback and plans a wake check', (t) async {
    final notes = FakeNotes();
    final u = await UiHarness.start(t, overrides: [noteGatewayProvider.overrideWithValue(notes)]);
    await t.runAsync(() => u.container.read(servicesProvider).start());
    await u.go('/sleep');
    await u.tap(find.text('Wake me at the planned time'));
    expect(find.text('Allow reminders?'), findsOneWidget);
    await u.tap(find.text('Continue'));
    expect(notes.asked, 1);
    expect(find.textContaining('Keep a second alarm'), findsOneWidget);
    await u.tap(find.text('Small sum'));
    await t.runAsync(() => u.container.read(servicesProvider).refreshNotes());
    final alarms = notes.pending.where((n) => n.alarm).toList();
    expect(alarms.length, greaterThanOrEqualTo(12));
    expect(alarms[1].at - alarms[0].at, 5 * 60000);
    await u.end();
  });

  testWidgets('the wake check ends with the right sum', (t) async {
    final u = await UiHarness.start(t, min: 425);
    await u.run('tool.set', {'tool': 'sleep', 'on': true});
    await u.run('settings.set', {'key': 'setupOff', 'value': true});
    await u.run('sleep.plan', {
      'data': {'alarmOn': true, 'wakeCheck': 'puzzle'},
    });
    expect(await t.runAsync(() => u.container.read(wakeServiceProvider).checkDue()), isTrue);
    await u.go('/wake');
    final sum = (find.textContaining(' + ').evaluate().first.widget as Text).data!.split(' + ').map(int.parse).reduce((a, b) => a + b);
    await u.tap(find.text('$sum'));
    await u.settle(8);
    expect(find.text('Choose your 3'), findsOneWidget);
    await u.tap(find.bySemanticsLabel('Close'));
    await u.tap(find.text('How was the night?'));
    await u.settle(4);
    expect(find.text('Save night'), findsOneWidget);
    await u.back();
    expect(await t.runAsync(() => u.container.read(wakeServiceProvider).checkDue()), isFalse);
    await u.end();
  });

  testWidgets('add a book, log pages, keep a quote', (t) async {
    final u = await UiHarness.start(t, at: '/books');
    await u.tap(find.text('Add a book'));
    await t.enterText(find.byType(TextField).at(0), 'The Long Orbit');
    await t.enterText(find.byType(TextField).at(2), '200');
    await u.tap(find.text('Save'));
    await u.tap(find.text('The Long Orbit'));
    await u.tap(find.text('Log pages'));
    await t.enterText(find.byType(TextField).last, '50');
    await u.tap(find.text('Save'));
    expect(find.text('page 50 of 200'), findsWidgets);
    await u.tap(find.text('Add'));
    await u.tap(find.text('Quote'));
    await t.enterText(find.byType(TextField).first, 'Slow is smooth.');
    await u.tap(find.text('Save'));
    expect(find.text('Slow is smooth.'), findsOneWidget);
    await u.end();
  });

  testWidgets('log a workout and run a work session', (t) async {
    final u = await UiHarness.start(t, at: '/sport');
    await u.tap(find.text('Log a workout'));
    await u.tap(find.text('Run'));
    await u.tap(find.text('Save workout'));
    expect(find.text('2 more this week'), findsOneWidget);
    await u.back();
    await u.go('/work');
    await u.tap(find.text('Start working'));
    expect(find.text('Stop'), findsOneWidget);
    u.h.forward(min: 50);
    await u.tap(find.text('Stop'));
    final s = await t.runAsync(() => u.h.app.store.list<WorkSession>());
    expect((s!.single.endedAt! - s.single.startedAt) ~/ 60000, 50);
    await u.end();
  });

  testWidgets('a reminder ignored five times can be moved or removed', (t) async {
    final u = await UiHarness.start(t);
    await u.run('habit.create', {
      'data': {'title': 'Stretch', 'reminderMin': 1000},
    });
    final id = (await t.runAsync(() => u.h.app.store.list<Habit>()))!.single.id;
    await u.run('settings.set', {
      'key': 'ignored',
      'value': {'habit:$id': 5},
    });
    await u.run('settings.set', {'key': 'setupOff', 'value': true});
    await u.tap(find.text('+1'));
    await u.tap(find.text('One reminder may not fit any more'));
    expect(find.textContaining('does not seem to fit'), findsOneWidget);
    await u.tap(find.text('Remove it'));
    expect(find.textContaining('does not seem to fit'), findsNothing);
    expect((await t.runAsync(() => u.h.app.store.list<Habit>()))!.single.reminderMin, isNull);
    await u.end();
  });
}
