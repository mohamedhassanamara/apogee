import 'package:apogee/core/ui.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_harness.dart';

const today = '2026-07-15';

void main() {
  Future<List<T>> all<T extends Entity>(WidgetTester t, UiHarness u, {String? where}) async =>
      (await t.runAsync(() => u.h.app.store.list<T>(where: where ?? '1 = 1')))!;
  Future<String> task(UiHarness u, String title, [Map<String, Object?> more = const {}]) async {
    await u.run('task.create', {
      'data': {'title': title, 'status': 'todo', ...more},
    });
    return (await u.real(() => u.h.app.store.list<Task>(where: 'title = ?', args: [title]))).single.id;
  }

  Finder field() => find.byType(TextField);

  testWidgets('the frog is the big card, with its first step and its moment', (t) async {
    final u = await UiHarness.start(t);
    final a = await task(u, 'Call Sam', {'priority': 3}), b = await task(u, 'Write the offer', {'estimateMin': 40});
    await u.run('checkin.morning', {
      'energy': 4,
      'priorities': [a, b],
      'frog': b,
    });
    await u.run('task.prepare', {'id': b, 'step': 'Open the last offer', 'cue': 'After lunch'});
    expect(find.text('Your frog, first thing'), findsOneWidget);
    expect(find.text('First: Open the last offer'), findsOneWidget);
    expect(find.text('After lunch'), findsOneWidget);
    // The next frog is one tap away in the list of priorities.
    await u.tap(find.text('Choose'));
    await u.tap(find.bySemanticsLabel('Make Call Sam the frog'));
    await u.tap(find.text('Save'));
    expect((await all<Task>(t, u, where: 'frog_day IS NOT NULL')).single.title, 'Call Sam');
    await u.end();
  });

  testWidgets('a topic asks for its first action once, a clear task never', (t) async {
    final u = await UiHarness.start(t);
    final id = await task(u, 'Website', {'scheduledDay': today});
    await u.go('/task/$id');
    await u.tap(find.text('Just 5 minutes'));
    expect(find.text('What is the first action?'), findsOneWidget);
    expect(await all<FocusSession>(t, u), isEmpty);
    await t.enterText(field().last, 'Write three words');
    await u.settle(1);
    await u.tap(find.text('Start with this'));
    expect((await all<FocusSession>(t, u)).single.taskId, id);
    expect((await all<Subtask>(t, u)).single.title, 'Write three words');
    await u.end();
  });

  testWidgets('"It is clear to me" starts at once and is remembered', (t) async {
    final u = await UiHarness.start(t);
    final id = await task(u, 'Website', {'scheduledDay': today});
    await u.go('/focus?task=$id');
    await u.tap(find.text('Start focus'));
    await u.tap(find.text('It is clear to me'));
    expect(await all<FocusSession>(t, u), hasLength(1));
    await u.run('focus.cancel');
    await u.tap(find.text('Start focus'));
    expect(find.text('What is the first action?'), findsNothing);
    expect(await all<FocusSession>(t, u, where: "status IN ('running','paused')"), hasLength(1));
    await u.end();
  });

  testWidgets('the limit of begun tasks asks, and lets go', (t) async {
    final u = await UiHarness.start(t);
    await u.run('settings.set', {'key': 'openLimit', 'value': 1});
    final a = await task(u, 'Write the offer'), b = await task(u, 'Call the bank', {'scheduledDay': today});
    await u.run('focus.start', {'taskId': a, 'plannedMin': 25});
    u.h.forward(min: 12);
    await u.run('focus.finish', {'outcome': 'partly'});
    await u.go('/task/$b');
    await u.tap(find.text('Just 5 minutes'));
    expect(find.text('1 task is begun already'), findsOneWidget);
    expect(find.text('Start anyway'), findsOneWidget);
    await u.tap(find.text('Someday').last);
    await u.tap(find.text('Start').last);
    expect((await all<Task>(t, u, where: "id = '$a'")).single.status, TaskStatus.someday);
    expect((await all<FocusSession>(t, u, where: "status = 'running'")).single.taskId, b);
    await u.end();
  });

  testWidgets('the day after a missed one offers one small thing', (t) async {
    final u = await UiHarness.start(t);
    final a = await task(u, 'Call Sam', {'scheduledDay': today});
    await u.run('habit.create', {
      'data': {'title': 'Read', 'minLabel': 'One page'},
    });
    await u.run('checkin.morning', {
      'energy': 4,
      'priorities': [a],
    });
    u.h.forward(min: 5);
    await u.run('task.complete', {'id': a});
    expect(find.text('Comeback mission'), findsNothing);
    u.h.forward(days: 2);
    await u.run('day.roll');
    await u.restart();
    expect(find.text('Comeback mission'), findsOneWidget);
    await u.tap(find.text('Read: One page'));
    expect((await all<Quest>(t, u, where: "kind = 'comeback'")).single.status, QuestStatus.done);
    await u.settle(3);
    expect(find.text('Comeback mission'), findsNothing);
    await u.end();
  });

  testWidgets('urge check: name it, leave it closed, see the pattern', (t) async {
    final u = await UiHarness.start(t, min: 20 * 60, at: '/screentime');
    for (var i = 0; i < 3; i++) {
      await u.tap(find.text('I feel like scrolling'));
      await t.pump(const Duration(seconds: 11));
      await u.settle();
      await u.tap(find.text(i == 0 ? 'Tired' : 'Bored'));
      await u.tap(find.text(i == 2 ? 'I open it anyway' : 'Leave it closed'));
    }
    expect((await all<Urge>(t, u)).map((x) => x.opened), [false, false, true]);
    await u.seek(find.text('Most often: Bored'));
    expect(find.text('Most often: Bored'), findsOneWidget);
    expect(find.text('Mostly in the evening.'), findsOneWidget);
    await u.seek(find.text('It stayed closed 2 of 3 times.'));
    expect(find.text('It stayed closed 2 of 3 times.'), findsOneWidget);
    await u.end();
  });

  testWidgets('leaving the urge check without an answer records nothing', (t) async {
    final u = await UiHarness.start(t, at: '/urge');
    await t.pump(const Duration(seconds: 11));
    await u.settle();
    expect(find.text('I open it anyway'), findsNothing);
    await u.tap(find.text('Leave it closed'));
    expect(await all<Urge>(t, u), isEmpty);
    await u.end();
  });

  testWidgets('a season from the start to the beacon', (t) async {
    final u = await UiHarness.start(t);
    await u.run('goal.create', {
      'data': {'title': 'Run 10 km', 'mode': 'tasks', 'identity': 'I am a runner'},
    });
    final goal = (await all<Goal>(t, u)).single;
    expect(goal.identity, 'I am a runner');
    await u.go('/season');
    await u.tap(find.bySemanticsLabel('Run 10 km'));
    await t.enterText(field().last, 'Summer of running');
    await u.settle(1);
    await u.tap(find.text('Start the season'));
    expect(find.text('Week 1 of 12'), findsOneWidget);
    for (var w = 0; w < 12; w++) {
      final id = await task(u, 'Run $w', {'goalId': goal.id, 'scheduledDay': Day.add('2026-07-13', w * 7 + 2)});
      u.h.forward(min: 5);
      await u.run('task.complete', {'id': id});
      u.h.forward(days: 7);
      await u.run('day.roll');
    }
    await u.restart();
    await u.go('/season');
    await u.tap(find.text('Land the season'));
    await u.settle(4);
    expect((await all<Season>(t, u)).single.status, SeasonStatus.done);
    expect((await all<ShopItem>(t, u, where: "key = 'decor.beacon'")).single.owned, isTrue);
    await u.end();
  });

  testWidgets('identity: written on a habit, counted on the station', (t) async {
    final u = await UiHarness.start(t, at: '/habit-edit');
    await t.enterText(field().at(0), 'Read before bed');
    await t.enterText(field().at(2), 'I am a reader');
    await u.settle(1);
    await u.tap(find.text('Add habit'));
    final h = (await all<Habit>(t, u)).single;
    expect(h.identity, 'I am a reader');
    await u.run('habit.log', {'id': h.id});
    await u.go('/station');
    await u.seek(find.text('I am a reader'));
    expect(find.text('1 vote this week, 1 in all'), findsOneWidget);
    await u.end();
  });

  testWidgets('the beacon is not for sale', (t) async {
    final u = await UiHarness.start(t, at: '/shop');
    await u.seek(find.text('Season beacon'));
    expect(find.text('Season beacon'), findsNothing);
    await u.end();
  });
}
