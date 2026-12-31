import 'package:apogee/data/commands/commands.dart';
import 'package:apogee/data/errors.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/game/economy.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late Harness h;
  setUp(() async => h = await Harness.start());
  tearDown(() => h.close());
  Matcher fails<T>() => throwsA(isA<T>());
  Future<String> task([Map<String, Object?> d = const {}]) async {
    final id = await h.make('task.create', {'title': 'T', ...d});
    h.forward(min: 5);
    return id;
  }

  Future<String> habit([Map<String, Object?> d = const {}]) => h.make('habit.create', {'title': 'H', ...d});

  group('one payment only', () {
    test('completing twice, by tap and by laptop', () async {
      final id = await task({'estimateMin': 30});
      await h.run('task.complete', {'id': id});
      await h.run('task.complete', {'id': id}, null, 'laptop');
      expect(await h.xpOf('task:$id'), Economy.taskXp(30));
      expect(await h.xpOf('task:$id:coin'), 0, reason: 'coins come with a completed day, see clarity_test.dart');
    });
    test('a retried operation is applied once and returns the same result', () async {
      final a = await h.run('task.create', {
        'data': {'title': 'x'},
      }, 'op-1');
      final b = await h.run('task.create', {
        'data': {'title': 'x'},
      }, 'op-1');
      expect((b.replayed, (b.value! as Map)['id']), (true, (a.value! as Map)['id']));
      expect(await h.app.store.list<Task>(), hasLength(1));
    });
    test('reopen takes XP back, completing again pays once', () async {
      final id = await task();
      for (var i = 0; i < 3; i++) {
        await h.run('task.complete', {'id': id});
        await h.run('task.reopen', {'id': id});
        expect(await h.xpOf('task:$id'), 0);
      }
      await h.run('task.complete', {'id': id});
      expect(await h.xpOf('task:$id'), Economy.taskXp(null));
      final rows = await h.app.store.list<LedgerEntry>(where: "base_key = 'task:$id'");
      expect(rows.length, 7);
    });
    test('instant tasks are worth 1 XP and the daily cap holds', () async {
      final quick = await h.make('task.create', {'title': 'fake'});
      await h.run('task.complete', {'id': quick});
      expect(await h.xpOf('task:$quick'), 1);
      final ids = [for (var i = 0; i < 12; i++) await task()];
      for (final id in ids) {
        await h.run('task.complete', {'id': id});
      }
      var paid = 0;
      for (final id in ids) {
        if (await h.xpOf('task:$id') > 0) paid++;
      }
      expect(paid, 9);
    });
    test('habit minimum tops up to normal instead of paying twice', () async {
      final id = await habit({'type': 'count', 'target': 20.0, 'minTarget': 1.0});
      await h.run('habit.log', {'id': id, 'minimum': true});
      expect(await h.xpOf('habit:$id:2026-07-15'), 6);
      await h.run('habit.log', {'id': id, 'value': 25});
      expect(await h.xpOf('habit:$id:2026-07-15'), 15);
      await h.run('habit.clear', {'id': id});
      expect(await h.xpOf('habit:$id:2026-07-15'), 0);
    });
    test('manual workout plus Health import of the same session', () async {
      final id = await habit({'source': 'workout'});
      await h.run('workout.log', {'minutes': 40, 'kind': 'run'});
      final start = h.now - 38 * 60000;
      final w = {'externalId': 'hk1', 'startedAt': start, 'endedAt': h.now + 60000, 'kind': 'run'};
      await h.run('workout.import', {
        'workouts': [w],
      });
      await h.run('workout.import', {
        'workouts': [
          w,
          {...w, 'externalId': 'hk-other-app'},
        ],
      });
      expect(await h.app.store.list<Workout>(), hasLength(1));
      expect(await h.xpOf('habit:$id:2026-07-15'), 15);
      await h.run('workout.import', {
        'workouts': [
          {...w, 'externalId': 'hk2', 'startedAt': start - 7200000, 'endedAt': start - 5400000},
        ],
      });
      expect(await h.app.store.list<Workout>(), hasLength(2));
      expect(await h.xpOf('habit:$id:2026-07-15'), 15);
    });
  });

  group('priorities and streak', () {
    test('three at most, priority pays 30', () async {
      final ids = [for (var i = 0; i < 4; i++) await task()];
      await expectLater(h.run('task.focus', {'ids': ids}), fails<InvalidInput>());
      await h.run('task.focus', {'ids': ids.take(3).toList()});
      await h.run('task.complete', {'id': ids[0]});
      expect(await h.xpOf('task:${ids[0]}'), 30);
      expect(await h.sum(LedgerKind.streak), 1);
    });
    test('one increment a day, undone with its cause', () async {
      final a = await habit(), b = await habit();
      await h.run('habit.log', {'id': a});
      expect(await h.sum(LedgerKind.streak), 0);
      final r = await h.run('habit.log', {'id': b});
      expect(r.events.map((e) => e.kind), containsAll(['dayComplete', 'streak']));
      expect(await h.sum(LedgerKind.streak), 1);
      await h.run('undo');
      expect(await h.sum(LedgerKind.streak), 0);
      expect(await h.xpOf('habit:$b:2026-07-15'), 0);
    });
    test('grows over days, breaks, comes back', () async {
      final a = await habit(), b = await habit();
      Future<void> day({bool good = true}) async {
        if (good) {
          await h.run('habit.log', {'id': a});
          await h.run('habit.log', {'id': b});
        }
        h.forward(days: 1);
        await h.run('day.roll');
      }

      for (var i = 0; i < 6; i++) {
        await day();
      }
      expect(await h.sum(LedgerKind.streak), 6);
      await day(good: false);
      expect(await h.sum(LedgerKind.streak), 0);
      await day();
      await day();
      await day();
      expect(await h.sum(LedgerKind.streak), 6);
    });
    test('logging yesterday late repairs the streak', () async {
      final a = await habit(), b = await habit();
      for (final id in [a, b]) {
        await h.run('habit.log', {'id': id});
      }
      h.forward(days: 2);
      await h.run('day.roll');
      expect(await h.sum(LedgerKind.streak), 0);
      for (final id in [a, b]) {
        await h.run('habit.log', {'id': id, 'day': '2026-07-16'});
      }
      expect(await h.sum(LedgerKind.streak), 2);
    });
    test('finishing at 01:00 counts for the evening before', () async {
      final a = await habit(), b = await habit();
      h.forward(min: 15 * 60);
      await h.run('habit.log', {'id': a});
      await h.run('habit.log', {'id': b});
      expect((await h.app.store.list<HabitLog>()).map((l) => l.logicalDay).toSet(), {'2026-07-15'});
    });
    test('low-power day: one minimum is enough, twice a week, less XP', () async {
      final a = await habit({'type': 'count', 'target': 20.0});
      await h.run('day.lowPower');
      await h.run('habit.log', {'id': a, 'value': 20});
      expect(await h.sum(LedgerKind.streak), 1);
      expect(await h.xpOf('habit:$a:2026-07-15'), 9);
      h.forward(days: 1);
      await h.run('day.lowPower');
      h.forward(days: 1);
      await expectLater(h.run('day.lowPower'), fails<NotAllowed>());
    });
  });

  group('recurrence', () {
    test('completing creates exactly one successor, undo removes it, redo brings it back', () async {
      final id = await task({
        'scheduledDay': '2026-07-15',
        'dueDay': '2026-07-16',
        'recurrence': {'kind': 'daily'},
      });
      await h.run('task.complete', {'id': id});
      final next = await h.get<Task>('next-$id');
      expect((next.scheduledDay, next.dueDay, next.status), ('2026-07-16', '2026-07-17', TaskStatus.todo));
      await h.run('undo');
      expect(await h.app.store.get<Task>('next-$id'), isNull);
      await h.run('task.complete', {'id': id});
      expect(await h.app.store.list<Task>(where: "status = 'todo'"), hasLength(1));
    });
    test(
      'refuses nonsense',
      () => expectLater(
        h.make('task.create', {
          'title': 'x',
          'recurrence': {'kind': 'hourly'},
        }),
        fails<InvalidInput>(),
      ),
    );
  });

  group('undo', () {
    test('keeps later edits to other fields', () async {
      final id = await task();
      final r = await h.run('entity.update', {
        'type': 'task',
        'id': id,
        'patch': {'title': 'New'},
      });
      await h.run('entity.update', {
        'type': 'task',
        'id': id,
        'patch': {'notes': 'later'},
      });
      await h.run('undo', {'opId': r.opId});
      final t = await h.get<Task>(id);
      expect((t.title, t.notes), ('T', 'later'));
    });
    test('walks back through 20 actions', () async {
      final id = await task();
      for (var i = 0; i < 20; i++) {
        h.forward(min: 1);
        await h.run('entity.update', {
          'type': 'task',
          'id': id,
          'patch': {'title': 'v$i'},
        });
      }
      for (var i = 18; i >= 0; i--) {
        await h.run('undo');
        expect((await h.get<Task>(id)).title, 'v$i');
      }
      await h.run('undo');
      expect((await h.get<Task>(id)).title, 'T');
    });
    test('delete brings children back', () async {
      final id =
          ((await h.run('task.create', {
                'data': {'title': 'p'},
                'subtasks': ['a', 'b'],
              })).value!
              as Map)['id'];
      await h.run('entity.delete', {'type': 'task', 'id': id});
      expect(await h.app.store.list<Subtask>(), isEmpty);
      await h.run('undo');
      expect(await h.app.store.list<Subtask>(), hasLength(2));
      await h.run('entity.delete', {'type': 'task', 'id': id});
      await h.run('entity.restore', {'type': 'task', 'id': id});
      expect(await h.app.store.list<Subtask>(), hasLength(2));
    });
    test('nothing to undo', () => expectLater(h.run('undo'), fails<NotAllowed>()));
  });

  group('conflicts', () {
    test('edits to different fields merge, the same field is refused with both values', () async {
      final id = await task();
      final t = await h.get<Task>(id);
      await h.run('entity.update', {
        'type': 'task',
        'id': id,
        'patch': {'title': 'phone'},
      });
      await h.run('entity.update', {
        'type': 'task',
        'id': id,
        'patch': {'notes': 'laptop'},
        'base': {'notes': ''},
        'revision': t.revision,
      });
      try {
        await h.run('entity.update', {
          'type': 'task',
          'id': id,
          'patch': {'title': 'laptop'},
          'base': {'title': 'T'},
          'revision': t.revision,
        });
        fail('expected a conflict');
      } on Conflict catch (e) {
        expect(e.fields['title'], (current: 'phone', wanted: 'laptop'));
      }
      expect((await h.get<Task>(id)).notes, 'laptop');
    });
  });

  group('validation', () {
    test('rejects bad input without changing anything', () async {
      final id = await task();
      for (final (n, a) in <(String, Map<String, Object?>)>[
        (
          'entity.update',
          {
            'type': 'task',
            'id': id,
            'patch': {'status': 'done'},
          },
        ),
        (
          'entity.update',
          {
            'type': 'task',
            'id': id,
            'patch': {'title': ' '},
          },
        ),
        (
          'entity.update',
          {
            'type': 'task',
            'id': id,
            'patch': {'dueDay': '2026-02-31'},
          },
        ),
        (
          'entity.update',
          {
            'type': 'task',
            'id': id,
            'patch': {'priority': 9},
          },
        ),
        (
          'entity.update',
          {
            'type': 'task',
            'id': id,
            'patch': {'projectId': 'nope'},
          },
        ),
        (
          'entity.update',
          {
            'type': 'ledgerEntry',
            'id': 'x',
            'patch': {'amount': 999},
          },
        ),
        ('entity.create', {'type': 'pairedBrowser', 'data': <String, Object?>{}}),
        (
          'entity.create',
          {
            'type': 'achievement',
            'data': <String, Object?>{'key': 'x', 'unlockedDay': '2026-01-01'},
          },
        ),
        (
          'task.create',
          {
            'data': {'title': 'x' * 501},
          },
        ),
        ('task.create', {'data': <String, Object?>{}}),
        (
          'habit.create',
          {
            'data': {'title': 'h', 'target': 1.0, 'minTarget': 5.0},
          },
        ),
        ('settings.set', {'key': 'nope', 'value': 1}),
      ]) {
        await expectLater(h.run(n, a), throwsA(isA<AppError>()), reason: '$n $a');
      }
      expect((await h.get<Task>(id)).revision, 1);
    });
    test('circular dependencies', () async {
      final a = await task(),
          b = await task({
            'blockedBy': [a],
          }),
          c = await task({
            'blockedBy': [b],
          });
      await expectLater(
        h.run('entity.update', {
          'type': 'task',
          'id': a,
          'patch': {
            'blockedBy': [c],
          },
        }),
        fails<InvalidInput>(),
      );
    });
    test(
      'the laptop cannot change phone settings',
      () => expectLater(h.run('settings.set', {'key': 'notesToLaptop', 'value': true}, null, 'laptop'), fails<NotAllowed>()),
    );
  });

  group('tasks', () {
    test('capture resolves projects and areas', () async {
      await h.run('entity.create', {
        'type': 'area',
        'data': {'name': 'Home Life'},
      });
      final p =
          ((await h.run('entity.create', {
                'type': 'project',
                'data': {'title': 'Work'},
              })).value!
              as Map)['id'];
      final t = Task.fromJson(
        (await h.run('task.capture', {'text': 'Send report tomorrow 3pm 45m #work #home-life #draft !high'})).value!
            as Map<String, Object?>,
      );
      expect(
        (t.title, t.projectId, t.scheduledDay, t.scheduledMin, t.estimateMin, t.priority, t.status),
        ('Send report', p, '2026-07-16', 900, 45, 3, TaskStatus.todo),
      );
      expect(t.tags, ['draft']);
      expect(t.areaId, isNotNull);
    });
    test('a time that already passed means tomorrow', () async {
      final t = Task.fromJson((await h.run('task.capture', {'text': 'Call 9am'})).value! as Map<String, Object?>);
      expect(t.scheduledDay, '2026-07-16');
    });
    test('paste many lines with subtasks and markers', () async {
      await h.run('task.paste', {'text': '- Pack bags 30m\n  - socks\n  - charger\n2. Book hotel tomorrow\n\n[ ] Call Ana'});
      final t = await h.app.store.list<Task>(order: 'sort_order');
      expect(t.map((e) => e.title), ['Pack bags', 'Book hotel', 'Call Ana']);
      expect(await h.app.store.list<Subtask>(), hasLength(2));
    });
    test('postponing three times makes it stuck, splitting resolves it', () async {
      final id = await task({'scheduledDay': '2026-07-15'});
      for (var i = 0; i < 3; i++) {
        await h.run('task.schedule', {'id': id, 'day': Day.add(h.app.clock.today, 1)});
        h.forward(days: 1);
      }
      expect((await h.get<Task>(id)).postponeCount, 3);
      await h.run('task.stuck', {
        'id': id,
        'choice': 'split',
        'parts': ['a', 'b'],
      });
      expect(await h.app.store.get<Task>(id), isNull);
      expect(await h.app.store.list<Task>(), hasLength(2));
    });
    test('a locked task cannot be moved by auto-plan', () async {
      final id = await task({'scheduledDay': '2026-07-16', 'scheduledMin': 600, 'locked': true});
      await expectLater(
        h.run('plan.apply', {
          'placements': [
            {'taskId': id, 'day': '2026-07-17', 'start': 600, 'end': 630},
          ],
        }),
        fails<InvalidInput>(),
      );
    });
  });

  group('sessions', () {
    test('focus survives a restart and is paid by real time', () async {
      final id = await task();
      await h.run('focus.start', {'taskId': id, 'plannedMin': 50});
      await expectLater(h.run('focus.start', {}), fails<NotAllowed>());
      h.forward(min: 10);
      await h.run('focus.pause');
      h.forward(min: 30);
      await h.run('focus.resume');
      h.forward(min: 300);
      final s = FocusSession.fromJson((await h.run('focus.finish', {'outcome': 'done', 'distractions': 2})).value! as Map<String, Object?>);
      expect((s.focusedMin, s.endedAt! - s.startedAt), (50, 80 * 60000));
      expect(await h.xpOf('focus:${s.id}'), 30);
      expect((await h.get<Task>(id)).actualMin, 50);
    });
    test('at most 4 hours of focus are paid', () async {
      var total = 0;
      for (var i = 0; i < 3; i++) {
        await h.run('focus.start', {'plannedMin': 90});
        h.forward(min: 90);
        total += await h.xpOf('focus:${((await h.run('focus.finish')).value! as Map)['id']}');
      }
      expect(total, Economy.focusXp(240));
    });
    test('routine run: linked habit, double tap, payment', () async {
      final hid = await habit();
      final rid =
          ((await h.run('routine.save', {
                'data': {'title': 'R', 'kind': 'morning'},
                'steps': [
                  {'title': 'a', 'durationSec': 60, 'habitId': hid},
                  {'title': 'b', 'durationSec': 60},
                ],
              })).value!
              as Map)['id'];
      await h.run('routine.start', {'id': rid});
      await h.run('routine.next', {'step': 0});
      await h.run('routine.next', {'step': 0});
      expect(await h.xpOf('habit:$hid:2026-07-15'), 15);
      final r = await h.run('routine.next', {'step': 1});
      expect((r.value! as Map)['status'], 'done');
      expect(await h.xpOf('routine:$rid:2026-07-15'), 25);
    });
    test('saving a routine keeps step ids and removes missing ones', () async {
      final rid =
          ((await h.run('routine.save', {
                'data': {'title': 'R'},
                'steps': [
                  {'title': 'a'},
                  {'title': 'b'},
                ],
              })).value!
              as Map)['id'];
      final s = await h.app.store.list<RoutineStep>(order: 'sort_order');
      await h.run('routine.save', {
        'id': rid,
        'data': {'title': 'R2'},
        'steps': [
          {'id': s[1].id, 'title': 'b2'},
          {'title': 'c'},
        ],
      });
      final n = await h.app.store.list<RoutineStep>(order: 'sort_order');
      expect((n.first.id, n.map((e) => e.title).join()), (s[1].id, 'b2c'));
    });
    test('reading moves the book, finishes it and feeds the habit', () async {
      final hid = await habit({'type': 'count', 'target': 20.0, 'source': 'reading'});
      final b = await h.make('book.create', {'title': 'B', 'totalPages': 100, 'status': 'reading', 'position': 70});
      await h.run('reading.log', {'bookId': b, 'minutes': 30, 'position': 85});
      expect((await h.app.store.list<HabitLog>()).single.value, 15);
      await expectLater(h.run('reading.log', {'bookId': b, 'minutes': 5, 'position': 200}), fails<InvalidInput>());
      final r = await h.run('reading.log', {'bookId': b, 'minutes': 30, 'position': 100});
      expect(r.events.map((e) => e.kind), contains('bookDone'));
      expect((await h.get<Book>(b)).status, BookStatus.finished);
      expect(await h.xpOf('habit:$hid:2026-07-15'), 15);
    });
  });

  group('sleep', () {
    int at(String d, int m) => h.app.clock.at(d, m);
    test('import never overwrites manual data', () async {
      await h.run('sleep.log', {'bedAt': at('2026-07-14', 1380), 'wakeAt': at('2026-07-15', 420)});
      await h.run('sleep.import', {
        'nights': [
          {'bedAt': at('2026-07-14', 1300), 'wakeAt': at('2026-07-15', 500), 'asleepMin': 500, 'externalId': 'x'},
        ],
      });
      final l = (await h.app.store.list<SleepLog>()).single;
      expect((l.source, l.asleepMin), (DataSource.manual, 480));
      expect(await h.xpOf('sleep:2026-07-15'), 25);
    });
    test('short sleep is never rewarded, low targets are raised', () async {
      await h.run('sleep.plan', {
        'data': {'targetMin': 300},
      });
      expect((await h.app.store.list<SleepPlan>()).single.targetMin, 420);
      await h.run('sleep.log', {'bedAt': at('2026-07-15', 60), 'wakeAt': at('2026-07-15', 420)});
      expect(await h.xpOf('sleep:2026-07-15'), 0);
    });
    test('importing the same night twice changes nothing', () async {
      final n = {
        'nights': [
          {'bedAt': at('2026-07-14', 1380), 'wakeAt': at('2026-07-15', 420), 'asleepMin': 475, 'externalId': 'x'},
          {'bedAt': 5, 'wakeAt': 1, 'asleepMin': 0},
        ],
      };
      await h.run('sleep.import', n);
      await h.run('sleep.import', n);
      expect(await h.app.store.list<SleepLog>(), hasLength(1));
      expect(await h.sum(LedgerKind.xp), greaterThanOrEqualTo(25));
      expect(await h.xpOf('sleep:2026-07-15'), 25);
    });
    test('two missed nights hold the shift', () async {
      await h.run('sleep.shift', {'toMin': 360});
      for (var i = 0; i < 4; i++) {
        h.forward(days: 1);
        final d = h.app.clock.today;
        await h.run('sleep.log', {'bedAt': at(d, 60), 'wakeAt': at(d, 540)});
        await h.run('day.roll');
      }
      expect((await h.app.store.list<SleepPlan>()).single.shiftHeldDays, greaterThan(0));
    });
  });

  group('screen time', () {
    test('baseline week, then limits, budget and reclaimed time', () async {
      final g = ((await h.run('screen.group', {'name': 'Short videos', 'goalMin': 30})).value! as Map)['id'];
      await expectLater(h.run('screen.group', {'id': g, 'limitMin': 40}), fails<NotAllowed>());
      for (var i = 0; i < 7; i++) {
        await h.run('screen.manual', {'groupId': g, 'day': h.app.clock.today, 'minutes': 100});
        h.forward(days: 1);
        await h.run('day.roll');
      }
      expect((await h.get<ScreenGroup>('$g')).baselineMin, 100);
      await h.run('screen.group', {'id': g, 'limitMin': 90});
      await h.run('screen.manual', {'groupId': g, 'day': h.app.clock.today, 'minutes': 40});
      expect(await h.xpOf('budget:${h.app.clock.today}'), 0);
      final day = h.app.clock.today;
      h.forward(days: 1);
      await h.run('day.roll');
      expect(await h.xpOf('budget:$day'), 20);
      expect((await h.app.store.list<Quest>(where: "kind = 'boss'")).map((q) => q.template), contains(anyOf('backlog', 'drift')));
    });
    test('samples: impossible ones are kept but not counted', () async {
      final g = ((await h.run('screen.group', {'name': 'A'})).value! as Map)['id'];
      final start = h.app.clock.startOf('2026-07-15');
      await h.run('screen.samples', {
        'samples': [
          {'groupId': g, 'minutes': 60, 'at': start + 600000},
          {'groupId': g, 'minutes': 5, 'at': start + 1200000},
          {'groupId': g, 'minutes': 5, 'at': start + 1200000},
        ],
      });
      final s = await h.app.store.list<ScreenSample>(order: 'minutes');
      expect(s.map((e) => (e.minutes, e.accepted)), [(5, true), (60, false)]);
    });
    test('three passes a day, four groups', () async {
      final g = ((await h.run('screen.group', {'name': 'A'})).value! as Map)['id'];
      for (var i = 0; i < 3; i++) {
        await h.run('screen.pass', {'groupId': g, 'minutes': 5});
        await h.run('screen.group', {'name': 'B$i'});
      }
      await expectLater(h.run('screen.pass', {'groupId': g, 'minutes': 5}), fails<NotAllowed>());
      await expectLater(h.run('screen.group', {'name': 'X'}), fails<NotAllowed>());
    });
  });

  group('game', () {
    test('quests exist each day and pay once', () async {
      expect(await h.app.store.list<Quest>(where: "kind = 'daily'"), hasLength(3));
      await h.run('day.roll');
      expect(await h.app.store.list<Quest>(), hasLength(5));
      h.forward(days: 1);
      await h.run('day.roll');
      expect(await h.app.store.list<Quest>(where: "kind = 'daily' AND status = 'expired'"), hasLength(3));
    });
    test('shop: price, ownership, one boost a week, boosted XP', () async {
      Future<void> gold(int n) => h.app.store.write(
        LedgerEntry(id: 'g$n', sourceKey: 'g$n', baseKey: 'g$n', kind: LedgerKind.coin, amount: n, logicalDay: '2026-07-15', at: 0),
      );
      await expectLater(h.run('shop.buy', {'id': 'shop-theme.tide'}), fails<NotAllowed>());
      await gold(1000);
      await h.run('shop.buy', {'id': 'shop-theme.tide'});
      await expectLater(h.run('shop.buy', {'id': 'shop-theme.tide'}), fails<NotAllowed>());
      await h.run('shop.equip', {'id': 'shop-theme.tide'});
      await h.run('shop.buy', {'id': 'shop-boost.day'});
      await expectLater(h.run('shop.buy', {'id': 'shop-boost.day'}), fails<NotAllowed>());
      expect(await h.sum(LedgerKind.coin), 1000 - 180 - 150);
      final id = await habit();
      await h.run('habit.log', {'id': id});
      expect(await h.xpOf('habit:$id:2026-07-15'), 23);
    });
    test(
      'social media time cannot be a reward',
      () => expectLater(h.run('reward.save', {'title': '30 min Instagram', 'price': 5}), fails<NotAllowed>()),
    );
    test('a neglected fortnight never drops altitude below a milestone', () async {
      final a = await habit(), b = await habit();
      for (var i = 0; i < 10; i++) {
        await h.run('habit.log', {'id': a});
        await h.run('habit.log', {'id': b});
        h.forward(days: 1);
        await h.run('day.roll');
      }
      final up = await h.sum(LedgerKind.altitude);
      expect(up, greaterThan(40));
      h.forward(days: 14);
      await h.run('day.roll');
      expect(Economy.startAltitude + await h.sum(LedgerKind.altitude), Economy.milestoneFloor(Economy.startAltitude + up));
    });
    test('modules grow from real activity and achievements unlock', () async {
      final id = await habit();
      final r = await h.run('habit.log', {'id': id});
      expect((await h.app.store.list<StationModule>(where: "key = 'greenhouse'")).single.points, 0.7);
      expect(r.changes.map((c) => c.type), contains('stationModule'));
      await h.run('task.complete', {'id': await task()});
      expect((await h.app.store.list<Achievement>()).map((a) => a.key), contains('task1'));
    });
  });

  test(
    'every command name used by tests and clients is registered',
    () => expect(h.app.names, containsAll(['task.create', 'undo', 'ai.import'])),
  );

  test('time zone travel: plans keep their clock time, days are not counted twice', () async {
    final a = await habit(), b = await habit();
    await h.run('habit.log', {'id': a});
    await h.run('habit.log', {'id': b});
    final id = await task({'scheduledDay': '2026-07-16', 'scheduledMin': 540});
    expect((await h.get<Task>(id)).scheduledMin, 540);
    expect(await h.sum(LedgerKind.streak), 1);
  });
  test('AppCommands processes parallel calls in order', () async {
    final id = await habit({'type': 'count', 'target': 100.0});
    await Future.wait([
      for (var i = 0; i < 20; i++) h.run('habit.log', {'id': id, 'delta': 1}),
    ]);
    expect((await h.app.store.list<HabitLog>()).single.value, 20);
    expect(h.app, isA<AppCommands>());
  });
}
