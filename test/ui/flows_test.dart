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
    await u.tap(find.bySemanticsLabel('Capture something'));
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

  testWidgets('an open title is saved at once, then gets one optional question', (t) async {
    final u = await UiHarness.start(t);
    await u.tap(find.bySemanticsLabel('Capture something'));
    await t.enterText(find.byType(TextField).first, 'Taxes');
    await u.settle(2);
    await u.tap(find.text('Save'));
    expect((await all<Task>(t, u)).single.title, 'Taxes');
    expect(find.text('What is the first small step?'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, 'Find last year\'s letter');
    await u.settle(2);
    await u.tap(find.text('Add step'));
    expect((await all<Task>(t, u)).single.title, 'Taxes');
    expect((await all<Subtask>(t, u)).single.title, 'Find last year\'s letter');
    await u.end();
  });

  testWidgets('choose your 3: two taps, a sentence when it is too much, and one fix', (t) async {
    final u = await UiHarness.start(t, min: 1230);
    for (final (title, m) in [('Write the offer', 120), ('Call Sam', 15)]) {
      await u.run('task.create', {
        'data': {'title': title, 'estimateMin': m},
      });
    }
    await u.go('/choose');
    await u.tap(find.text('Write the offer'));
    await u.tap(find.text('Call Sam'));
    expect(find.textContaining('is free today'), findsOneWidget);
    await u.tap(find.text('Move "Write the offer" to tomorrow'));
    await u.tap(find.text('This is my day'));
    final tasks = {for (final x in await all<Task>(t, u)) x.title: x};
    expect((tasks['Call Sam']!.focusDay, tasks['Write the offer']!.focusDay), ('2026-07-15', null));
    expect(tasks['Write the offer']!.scheduledDay, '2026-07-16');
    expect((await all<CheckIn>(t, u)).single.kind, CheckInKind.morning);
    await u.end();
  });

  testWidgets('from an empty app to a finished task: write, start, done', (t) async {
    final u = await UiHarness.start(t);
    await u.tap(find.text('Write it down'));
    await t.enterText(find.byType(TextField).first, 'Call the dentist');
    await u.tap(find.text('Save'));
    expect(find.text('Do this now'), findsOneWidget);
    // One tap starts it.
    await u.tap(find.text('Start'));
    expect(find.text('25:00'), findsOneWidget);
    u.h.forward(min: 4);
    await u.tap(find.text('The task is finished'));
    expect(find.text('Everything you chose is done'), findsOneWidget);
    await u.tap(find.text('Back to Today'));
    expect(find.text('Everything you chose is finished'), findsOneWidget);
    expect((await all<Task>(t, u)).single.status, TaskStatus.done);
    await u.end();
  });

  testWidgets('just 5 minutes ends with a choice and never punishes', (t) async {
    final u = await UiHarness.start(t);
    await u.run('task.capture', {'text': 'Sort the garage', 'today': true});
    await u.tap(find.text('Just 5 minutes'));
    expect(find.text('5:00'), findsOneWidget);
    u.h.forward(min: 5);
    await u.settle(3);
    expect(find.text('You started. That was the hard part.'), findsOneWidget);
    await u.tap(find.text('Stop here, that counts'));
    expect(find.text('Good. You moved it forward.'), findsOneWidget);
    await u.tap(find.text('Back to Today'));
    final task = (await all<Task>(t, u)).single;
    expect((task.status, task.postponeCount, task.focusDay), (TaskStatus.todo, 0, '2026-07-15'));
    await u.end();
  });

  testWidgets('overwhelmed: empty the head, one thing stays, everything comes back', (t) async {
    final u = await UiHarness.start(t);
    await u.run('task.capture', {'text': 'Write the offer', 'today': true});
    await u.tap(find.text('I\'m overwhelmed'));
    await t.enterText(find.byType(TextField), 'Call the dentist\nPay the rent\nAnswer Sam');
    await u.tap(find.text('Next'));
    await u.tap(find.text('Pay the rent'));
    await u.tap(find.text('Only this for now'));
    expect(find.text('Only this'), findsOneWidget);
    expect(find.text('Pay the rent'), findsOneWidget);
    expect(find.text('Write the offer'), findsNothing);
    await u.tap(find.text('Bring everything back'));
    expect(find.text('Write the offer'), findsOneWidget);
    expect(await all<Task>(t, u), hasLength(4));
    await u.end();
  });

  testWidgets('complete a habit once, undo by tapping again', (t) async {
    final u = await UiHarness.start(t);
    await u.run('habit.create', {
      'data': {'title': 'Make the bed'},
    });
    // The habit switched its tool on, and Today shows one line for it.
    await u.go('/habits');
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

  testWidgets('a session keeps its time while the app is gone', (t) async {
    final u = await UiHarness.start(t, at: '/focus');
    await u.tap(find.text('Start'));
    expect(find.text('25:00'), findsOneWidget);
    u.h.forward(min: 10);
    await u.restart();
    await u.go('/focus');
    expect(find.text('15:00'), findsOneWidget);
    u.h.forward(min: 200);
    await u.settle(2);
    await u.tap(find.text('Finish'));
    final s = (await all<FocusSession>(t, u)).single;
    expect((s.focusedMin, s.status, s.outcome), (25, RunStatus.done, FocusOutcome.done));
    await u.end();
  });

  testWidgets('close the day: one tap for each open task and a first one for tomorrow', (t) async {
    final u = await UiHarness.start(t, min: 21 * 60 + 30);
    for (final title in ['Sort photos', 'Old idea']) {
      await u.run('task.create', {
        'data': {'title': title, 'scheduledDay': '2026-07-15'},
      });
    }
    // Nothing was finished, so it opens on what is left.
    await u.tap(find.text('Close the day').last);
    await u.tap(find.text('Remove').last);
    await u.tap(find.text('Move it to tomorrow'));
    expect(find.text('Where does tomorrow start?'), findsOneWidget);
    final left = (await all<Task>(t, u)).single;
    await u.tap(find.text(left.title));
    await u.tap(find.text('Write one line about today'));
    await t.enterText(find.byType(TextField), 'Good day');
    await u.tap(find.text('Close the day'));
    final task = (await all<Task>(t, u)).single;
    expect((task.scheduledDay, task.focusDay), ('2026-07-16', '2026-07-16'));
    expect((await all<CheckIn>(t, u)).single.note, 'Good day');
    expect(find.text('That was enough for today'), findsOneWidget);
    expect(find.text('Tomorrow starts with "${left.title}".'), findsOneWidget);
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
    await u.go('/plan?view=days');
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

  testWidgets('large text and a small phone do not overflow', (t) async {
    final u = await UiHarness.start(t, size: smallPhone, demo: true, text: 1.6);
    for (final p in [
      '/today',
      '/plan',
      '/progress',
      '/focus',
      '/station',
      '/me',
      '/goal-edit',
      '/habit-edit',
      '/routine-edit',
      '/choose',
      '/close',
    ]) {
      await u.go(p);
      expect(t.takeException(), isNull, reason: p);
    }
    await u.end();
  });
}
