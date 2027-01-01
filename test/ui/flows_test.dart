import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

void main() {
  Future<List<T>> all<T extends Entity>(WidgetTester t, UiHarness u, {String where = '1'}) async =>
      (await t.runAsync(() => u.h.app.store.list<T>(where: where)))!;

  testWidgets('capture shows the understood parts and saves them', (t) async {
    final u = await UiHarness.start(t);
    await u.tap(find.bySemanticsLabel('Quick capture'));
    await t.enterText(find.byType(TextField).last, 'Call the bank tomorrow 3pm 20m !high');
    await u.settle(2);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('15:00'), findsOneWidget);
    // Switching a part off keeps the words in the title.
    await u.tap(find.bySemanticsLabel('Keep "High priority" as plain text'));
    await u.tap(find.text('Save'));
    final task = (await all<Task>(t, u)).single;
    expect(task.title, 'Call the bank !high');
    expect((task.scheduledDay, task.scheduledMin, task.estimateMin, task.priority), ('2026-07-16', 900, 20, 0));
    await u.end();
  });

  testWidgets('plan a day: launch, priorities, accepted plan', (t) async {
    final u = await UiHarness.start(t, min: 450);
    await u.run('task.create', {
      'data': {'title': 'Write the offer', 'estimateMin': 60, 'scheduledDay': '2026-07-15'},
    });
    await u.tap(find.text('Begin'));
    await u.tap(find.text('That is right'));
    await u.tap(find.bySemanticsLabel('Energy 4 of 5, Good'));
    await u.tap(find.text('Next'));
    await u.tap(find.text('Write the offer'));
    await u.tap(find.text('Next'));
    expect(find.text('How will you start?'), findsOneWidget);
    await t.enterText(find.byType(TextField).at(0), 'Open the last offer');
    await u.settle(1);
    await u.tap(find.text('After breakfast'));
    expect(find.text('After breakfast, then: Open the last offer'), findsOneWidget);
    await u.tap(find.text('Next'));
    expect(find.text('Your day'), findsOneWidget);
    await u.tap(find.text('Use this plan'));
    final task = (await all<Task>(t, u)).single;
    expect((task.focusDay, task.frogDay, task.cue), ('2026-07-15', '2026-07-15', 'After breakfast'));
    expect((await all<Subtask>(t, u)).single.title, 'Open the last offer');
    expect(task.scheduledMin, isNotNull);
    expect((await all<SleepLog>(t, u)).single.logicalDay, '2026-07-15');
    expect((await all<CheckIn>(t, u)).single.energy, 4);
    expect(find.text('Write the offer'), findsWidgets);
    await u.end();
  });

  testWidgets('complete a habit once, undo by tapping again', (t) async {
    final u = await UiHarness.start(t);
    await u.run('habit.create', {
      'data': {'title': 'Make the bed'},
    });
    await u.tap(find.bySemanticsLabel('Complete Make the bed'));
    expect((await all<HabitLog>(t, u)).single.level, LogLevel.normal);
    expect(await t.runAsync(() => u.h.sum(LedgerKind.xp)), greaterThanOrEqualTo(15));
    await u.tap(find.bySemanticsLabel('Undo Make the bed'));
    expect(await all<HabitLog>(t, u), isEmpty);
    await u.end();
  });

  testWidgets('run a routine from a template to the end', (t) async {
    final u = await UiHarness.start(t, at: '/routine-edit?template=workStart');
    await u.tap(find.text('Save'));
    final r = (await all<Routine>(t, u)).single;
    await u.go('/routine/${r.id}');
    await u.tap(find.text('Start, 7m'));
    for (var i = 0; i < 3; i++) {
      u.h.forward(min: 2);
      await u.tap(find.bySemanticsLabel('Step done'));
    }
    expect(find.text('All steps done'), findsOneWidget);
    expect((await all<RoutineRun>(t, u)).single.status, RunStatus.done);
    await u.end();
  });

  testWidgets('focus keeps its time while the app is gone', (t) async {
    final u = await UiHarness.start(t, at: '/focus');
    await u.tap(find.text('Start focus'));
    expect(find.text('25:00'), findsOneWidget);
    u.h.forward(min: 10);
    await u.restart();
    await u.go('/focus');
    expect(find.text('15:00'), findsOneWidget);
    u.h.forward(min: 200);
    await u.settle(2);
    await u.tap(find.text('Finish'));
    await u.tap(find.text('Finished'));
    final s = (await all<FocusSession>(t, u)).single;
    expect((s.focusedMin, s.status, s.outcome), (25, RunStatus.done, FocusOutcome.done));
    await u.end();
  });

  testWidgets('evening landing moves leftovers and picks a first task', (t) async {
    final u = await UiHarness.start(t, min: 21 * 60);
    await u.run('task.create', {
      'data': {'title': 'Sort photos', 'scheduledDay': '2026-07-15'},
    });
    await u.go('/landing');
    await u.tap(find.text('Next'));
    await u.tap(find.text('Tomorrow'));
    expect(find.text('Nothing left open'), findsOneWidget);
    await u.tap(find.text('Next'));
    await t.enterText(find.byType(TextField), 'Good day');
    await u.tap(find.text('Next'));
    await u.tap(find.text('Sort photos'));
    await u.tap(find.text('Next'));
    await t.enterText(find.byType(TextField).at(0), 'Open the first album');
    await t.enterText(find.byType(TextField).at(1), 'When the coffee is ready');
    await u.settle(1);
    await u.tap(find.text('Land the day'));
    final task = (await all<Task>(t, u)).single;
    expect((task.scheduledDay, task.focusDay, task.frogDay), ('2026-07-16', '2026-07-16', '2026-07-16'));
    expect(task.cue, 'When the coffee is ready');
    expect((await all<Subtask>(t, u)).single.title, 'Open the first album');
    expect((await all<CheckIn>(t, u)).single.note, 'Good day');
    await u.end();
  });

  testWidgets('a task postponed three times asks what it needs', (t) async {
    final u = await UiHarness.start(t);
    await u.run('task.create', {
      'data': {'title': 'Tax papers', 'scheduledDay': '2026-07-15'},
    });
    final id = (await all<Task>(t, u)).single.id;
    for (var i = 1; i <= 3; i++) {
      await u.run('task.schedule', {'id': id, 'day': Day.add('2026-07-15', i)});
      u.h.forward(days: 1);
    }
    await u.restart();
    await u.go('/plan');
    await u.tap(find.byIcon(LucideIcons.lifeBuoy));
    await u.tap(find.text('It is too big'));
    await t.enterText(find.byType(TextField).at(0), 'Find the folder');
    await t.enterText(find.byType(TextField).at(1), 'Fill page one');
    await u.settle(1);
    await u.tap(find.text('Split it'));
    final open = await all<Task>(t, u, where: "status IN ('todo','inbox')");
    expect(open.map((e) => e.title), containsAll(['Find the folder', 'Fill page one']));
    await u.end();
  });

  testWidgets('one tap on Start runs the timer, and finishing leads to the next priority', (t) async {
    final u = await UiHarness.start(t, min: 15 * 60);
    for (final x in ['Write the offer', 'Call Sam']) {
      await u.run('task.create', {
        'data': {'title': x, 'estimateMin': 20},
      });
    }
    final tasks = await all<Task>(t, u),
        ids = [
          for (final x in ['Write the offer', 'Call Sam']) tasks.singleWhere((t) => t.title == x).id,
        ];
    await u.run('task.focus', {'ids': ids});
    await u.tap(find.text('Start, 20m'));
    expect(find.text('20:00'), findsOneWidget);
    await u.tap(find.text('Finish now'));
    await u.tap(find.text('Finished, complete the task'));
    // The first finished task of the day is celebrated. One tap goes on.
    await t.tapAt(const Offset(200, 300));
    await u.settle(20);
    // Not the finished task again: the next one, ready to start.
    expect(find.text('Start focus'), findsOneWidget);
    expect(find.text('Call Sam'), findsOneWidget);
    await u.tap(find.text('Start focus'));
    expect((await all<FocusSession>(t, u, where: "status = 'running'")).single.taskId, ids[1]);
    await u.end();
  });

  testWidgets('just 5 minutes, from the big card', (t) async {
    final u = await UiHarness.start(t, min: 15 * 60);
    await u.run('task.create', {
      'data': {'title': 'Tidy up', 'scheduledDay': '2026-07-15'},
    });
    await u.tap(find.text('Just 5 minutes'));
    expect(find.text('5:00'), findsOneWidget);
    await u.end();
  });

  testWidgets('a new task is on Today the moment it is saved', (t) async {
    final u = await UiHarness.start(t, min: 15 * 60);
    Future<void> add(String s) async {
      await u.tap(find.bySemanticsLabel('Quick capture'));
      await t.enterText(find.byType(TextField).last, s);
      await u.settle(2);
      await u.tap(find.text('Save'));
      await u.settle(3);
    }

    await add('Buy stamps');
    expect(find.text('Buy stamps'), findsOneWidget);
    expect(find.text('Inbox 1'), findsOneWidget);
    await add('Water the plants today');
    expect(find.text('Water the plants'), findsWidgets);
    await add('One\nTwo\nThree');
    expect(await all<Task>(t, u), hasLength(5));
    await u.end();
  });

  testWidgets('large text and a small phone do not overflow', (t) async {
    final u = await UiHarness.start(t, size: smallPhone, demo: true, text: 1.6);
    for (final p in ['/today', '/plan', '/focus', '/station', '/me', '/goal-edit', '/habit-edit', '/routine-edit', '/launch']) {
      await u.go(p);
      expect(t.takeException(), isNull, reason: p);
    }
    await u.end();
  });
}
