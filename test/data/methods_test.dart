import 'package:apogee/data/errors.dart';
import 'package:apogee/data/read/seasons.dart';
import 'package:apogee/data/read/views.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/game/economy.dart';
import 'package:apogee/domain/goals/season.dart';
import 'package:apogee/domain/screentime/urges.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late Harness h;
  setUp(() async => h = await Harness.start());
  tearDown(() => h.close());
  Future<String> task(String title, [Map<String, Object?> more = const {}]) =>
      h.make('task.create', {'title': title, 'status': 'todo', ...more});

  group('frog', () {
    test('is one of the priorities, goes first and pays most, once a day', () async {
      final a = await task('A'), b = await task('B'), c = await task('C');
      await h.run('task.focus', {
        'ids': [a, b, c],
        'frog': b,
      });
      h.forward(min: 5);
      final plan = await Views(h.app).autoPlan(from: '2026-07-15', to: '2026-07-15');
      expect(plan.placed.first.taskId, b);
      await h.run('task.complete', {'id': b});
      expect(await h.xpOf('task:$b'), Economy.frogTask);
      // Moving the mark does not pay a second time.
      await h.run('task.frog', {'id': a});
      await h.run('task.complete', {'id': a});
      expect(await h.xpOf('task:$a'), Economy.priorityTask);
      await h.run('task.reopen', {'id': b});
      expect(await h.xpOf('task:$b'), 0);
    });

    test('only one at a time, and never outside the priorities', () async {
      final a = await task('A'), b = await task('B');
      await h.run('task.frog', {'id': a});
      expect((await h.get<Task>(a)).focusDay, '2026-07-15');
      await h.run('task.frog', {'id': b});
      expect((await h.get<Task>(a)).frogDay, null);
      expect((await h.get<Task>(a)).focusDay, '2026-07-15');
      await h.run('task.focus', {
        'ids': [a],
      });
      expect((await h.get<Task>(b)).frogDay, null);
      expect(
        () => h.run('task.focus', {
          'ids': [a],
          'frog': b,
        }),
        throwsA(isA<InvalidInput>()),
      );
    });

    test('a fourth priority is refused, also as the frog', () async {
      final ids = [
            for (final t in ['A', 'B', 'C']) await task(t),
          ],
          d = await task('D');
      await h.run('task.focus', {'ids': ids});
      await expectLater(h.run('task.frog', {'id': d}), throwsA(isA<InvalidInput>()));
      expect((await h.get<Task>(d)).focusDay, null);
    });

    test('an unfinished one stays the frog, moving it to another day takes the mark away', () async {
      final a = await task('A');
      await h.run('task.frog', {'id': a});
      h.forward(days: 1);
      await h.run('day.roll');
      await h.run('task.complete', {'id': a});
      expect(await h.xpOf('task:$a'), Economy.frogTask);
      final b = await task('B');
      await h.run('task.frog', {'id': b});
      await h.run('task.schedule', {'id': b, 'day': '2026-07-20'});
      expect((await h.get<Task>(b)).frogDay, null);
    });

    test('leaving out a priority from yesterday really removes it', () async {
      final a = await task('A'), b = await task('B');
      await h.run('task.focus', {
        'ids': [a],
      });
      h.forward(days: 1);
      await h.run('day.roll');
      await h.run('task.focus', {
        'ids': [b],
      });
      expect((await h.get<Task>(a)).focusDay, null);
    });
  });

  test('the evening chooses the frog of tomorrow with its first step and its moment', () async {
    final a = await task('Website');
    await h.run('checkin.evening', {'nextTaskId': a, 'step': 'Write the headline', 'cue': 'When I sit down with my coffee'});
    final t = await h.get<Task>(a);
    expect((t.frogDay, t.focusDay, t.scheduledDay, t.cue), ('2026-07-16', '2026-07-16', '2026-07-16', 'When I sit down with my coffee'));
    expect((await h.app.store.list<Subtask>()).single.title, 'Write the headline');
    expect(h.app.settings.current.strings('stepAsked'), [a]);
    // Saying it again adds nothing.
    await h.run('task.prepare', {'id': a, 'step': 'Write the headline', 'cue': ''});
    expect(await h.app.store.list<Subtask>(), hasLength(1));
    expect((await h.get<Task>(a)).cue, null);
  });

  group('never miss twice', () {
    Future<List<Quest>> missions() => h.app.store.list<Quest>(where: "kind = 'comeback'");
    Future<void> goodDay() async {
      final a = await task('A');
      await h.run('task.focus', {
        'ids': [a],
      });
      h.forward(min: 5);
      await h.run('task.complete', {'id': a});
    }

    test('nobody is called back from a day that never began', () async {
      h.forward(days: 1);
      await h.run('day.roll');
      expect(await missions(), isEmpty);
    });

    test('the day after a miss has a small mission, and one small thing completes it', () async {
      await goodDay();
      h.forward(days: 1);
      await h.run('day.roll');
      expect(await missions(), isEmpty);
      h.forward(days: 1);
      await h.run('day.roll');
      final m = (await missions()).single;
      expect((m.periodDay, m.status), ('2026-07-17', QuestStatus.active));
      final habit = await h.make('habit.create', {'title': 'Read', 'type': 'count', 'target': 20.0, 'minTarget': 1.0});
      final r = await h.run('habit.log', {'id': habit, 'minimum': true});
      expect(r.events.map((e) => e.kind), contains('backOnBoard'));
      expect(await h.xpOf('quest:${m.id}'), Economy.comebackXp);
      // The next day is an ordinary one, unless this one was missed as well.
      await goodDay();
      h.forward(days: 1);
      await h.run('day.roll');
      expect(await missions(), hasLength(1));
    });
  });

  group('season', () {
    late String goal;
    // Wednesday 15 July 2026: the season starts on Monday the 13th.
    setUp(() async => goal = await h.make('goal.create', {'title': 'Write a book', 'identity': 'a writer'}));
    Future<Season> start() async => h.get<Season>(
      ((await h.run('season.start', {
                'title': 'The book',
                'goalIds': [goal],
              })).value!
              as Map)['id']!
          as String,
    );

    test('only one runs, with one to three active goals, from a Monday', () async {
      final s = await start();
      expect((s.startDay, SeasonEngine.endDay(s)), ('2026-07-13', '2026-10-04'));
      await expectLater(start(), throwsA(isA<NotAllowed>()));
      await h.run('season.end', {'id': s.id});
      await expectLater(h.run('season.start', {'title': 'x', 'goalIds': <String>[]}), throwsA(isA<InvalidInput>()));
      await expectLater(
        h.run('season.start', {
          'title': 'x',
          'goalIds': [goal],
          'startDay': '2026-07-15',
        }),
        throwsA(isA<InvalidInput>()),
      );
    });

    test('a week is scored from the plan it ended with', () async {
      final s = await start();
      final ids = [
        for (var i = 0; i < 5; i++) await task('Page $i', {'goalId': goal, 'scheduledDay': '2026-07-16'}),
      ];
      h.forward(min: 5);
      for (final id in ids.take(3)) {
        await h.run('task.complete', {'id': id});
      }
      final v = (await SeasonView.active(h.app.store, h.app.clock.today))!;
      expect((v.week, v.scores[1]!.done, v.scores[1]!.planned), (1, 3, 5));
      h.forward(days: 5);
      await h.run('day.roll');
      expect(SeasonEngine.recorded(await h.get<Season>(s.id), 1)!.toJson(), {'planned': 5, 'done': 3});
      expect(await h.xpOf('seasonweek:${s.id}:1'), 0);
      // Cleaning up on Monday does not turn it into a strong week.
      await h.run('task.schedule', {'ids': ids.skip(3).toList(), 'day': '2026-07-21'});
      await h.run('day.roll');
      expect(SeasonEngine.recorded(await h.get<Season>(s.id), 1)!.toJson(), {'planned': 5, 'done': 3});
    });

    test('a habit logged late still counts, and its undo takes the reward back', () async {
      final habit = await h.make('habit.create', {'title': 'Write', 'goalId': goal, 'schedule': 'perWeek', 'perWeek': 2});
      final s = await start();
      await h.run('habit.log', {'id': habit});
      h.forward(days: 5);
      await h.run('day.roll');
      expect(await h.xpOf('seasonweek:${s.id}:1'), 0);
      final late = await h.run('habit.log', {'id': habit, 'day': '2026-07-17'});
      expect(await h.xpOf('seasonweek:${s.id}:1'), Economy.strongWeekXp);
      await h.run('undo', {'opId': late.opId});
      expect(await h.xpOf('seasonweek:${s.id}:1'), 0);
      expect(SeasonEngine.recorded(await h.get<Season>(s.id), 1)!.done, 1);
    });

    test('six strong weeks bring the beacon, and it cannot be bought', () async {
      final s = await start();
      await expectLater(h.run('season.finish', {'id': s.id}), throwsA(isA<NotAllowed>()));
      for (var w = 0; w < 12; w++) {
        final id = await task('Chapter $w', {'goalId': goal, 'scheduledDay': h.app.clock.today});
        h.forward(min: 5);
        if (w.isEven) await h.run('task.complete', {'id': id});
        h.forward(days: 7);
        await h.run('day.roll');
      }
      final beacon = (await h.app.store.list<ShopItem>(where: "key = 'decor.beacon'")).single;
      await expectLater(h.run('shop.buy', {'id': beacon.id}), throwsA(isA<NotAllowed>()));
      final r = await h.run('season.finish', {'id': s.id});
      expect(r.value, {'strong': 6, 'beacon': true});
      expect(await h.xpOf('season:${s.id}'), Economy.seasonXp);
      expect((await h.get<ShopItem>(beacon.id)).owned, isTrue);
      expect(await SeasonView.active(h.app.store, h.app.clock.today), null);
    });

    test('a season where nothing happened pays nothing, one with a little still lands', () async {
      final s = await start();
      h.forward(days: 84);
      await h.run('day.roll');
      expect((await h.run('season.finish', {'id': s.id})).value, {'strong': 0, 'beacon': false});
      expect(await h.xpOf('season:${s.id}'), 0);
    });

    test('identity votes come from habits, tasks and sessions', () async {
      final habit = await h.make('habit.create', {'title': 'Morning pages', 'identity': 'A writer '});
      await h.run('habit.log', {'id': habit});
      final t = await task('Outline', {'goalId': goal});
      await h.run('focus.start', {'taskId': t, 'plannedMin': 25});
      h.forward(min: 25);
      await h.run('focus.finish', {'outcome': 'done', 'completeTask': true});
      final v = (await IdentityVotes.all(h.app.store, h.app.clock.today)).single;
      expect((v.name.toLowerCase(), v.week, v.total), ('a writer', 3, 3));
      h.forward(days: 7);
      final later = (await IdentityVotes.all(h.app.store, h.app.clock.today)).single;
      expect((later.week, later.total), (0, 3));
    });
  });

  test('urge checks tell what was behind them, without counting as passes', () async {
    final g = ((await h.run('screen.group', {'name': 'Social'})).value! as Map)['id']! as String;
    for (var i = 0; i < 3; i++) {
      await h.run('screen.urge', {'groupId': g, 'feeling': 'bored'});
    }
    await h.run('screen.pass', {'groupId': g, 'minutes': 5, 'feeling': 'tired'});
    final p = UrgePattern.of(await h.app.store.list<Urge>(), h.app.clock.minuteOf);
    expect((p.total, p.closed, p.top, p.part), (4, 3, Feeling.bored, DayPart.morning));
    expect(await h.app.store.list<ScreenPass>(), hasLength(1));
    expect(h.app.allowedOnLaptop('screen.urge'), isFalse);
  });
}
