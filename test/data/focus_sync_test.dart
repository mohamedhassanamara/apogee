import 'package:apogee/data/errors.dart';
import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/game/economy.dart';
import 'package:apogee/domain/routines/player.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Sessions the laptop ran while the phone was away.
void main() {
  late Harness h;
  setUp(() async => h = await Harness.start());
  tearDown(() => h.close());
  int ago(int min) => h.now - min * 60000;
  Matcher refused<T>() => throwsA(isA<T>());

  Map<String, Object?> done(String id, int from, int to, [Map<String, Object?> more = const {}]) => {
    'id': id,
    'status': 'done',
    'startedAt': ago(from),
    'endedAt': ago(to),
    'plannedMin': 25,
    'outcome': 'done',
    ...more,
  };
  Future<Map<String, Object?>> sync(Map<String, Object?> s, [Map<String, Object?> more = const {}, String? op]) async =>
      ((await h.run('focus.sync', {'session': s, ...more}, op, 'Laptop')).value! as Map).cast();
  Future<Map<String, Object?>> start([int planned = 50]) async =>
      ((await h.run('focus.start', {'id': 'p', 'plannedMin': planned})).value! as Map).cast();

  test('a whole session arrives with its real times and pays once', () async {
    final task = await h.make('task.create', {'title': 'Essay'});
    await h.run('task.focus', {
      'ids': [task],
    });
    final hid = await h.make('habit.create', {'title': 'Deep work', 'type': 'duration', 'target': 25.0, 'source': 'focus'});
    h.forward(min: 180);
    final s = done('a', 100, 60, {'taskId': task, 'pausedMs': 15 * 60000, 'intention': 'Intro'});
    for (final op in ['x', 'x', 'y']) {
      final r = await sync(s, {'completeTask': true}, op);
      expect((r['focusedMin'], r['startedAt'], r['endedAt'], r['intention']), (25, ago(100), ago(60), 'Intro'));
    }
    expect(await h.xpOf('focus:a'), Economy.focusXp(25));
    final t = await h.get<Task>(task);
    expect((t.actualMin, t.status, t.completedAt, t.completedDay), (25, TaskStatus.done, ago(60), '2026-07-15'));
    expect((await h.app.store.list<HabitLog>(where: 'habit_id = ?', args: [hid])).single.value, 25);
  });

  test('a session that still runs carries on here', () async {
    await sync({'id': 'a', 'status': 'running', 'startedAt': ago(10), 'plannedMin': 50, 'pausedMs': 120000});
    final s = await h.get<FocusSession>('a');
    expect((s.status, FocusTimer.remainingSec(s, h.now)), (RunStatus.running, 42 * 60));
    h.forward(min: 60);
    expect(((await h.run('focus.finish')).value! as Map)['focusedMin'], 50);
  });

  test('impossible times are refused, small clock differences are not', () async {
    await expectLater(sync(done('a', -10, -20)), refused<InvalidInput>());
    await expectLater(sync(done('a', 10, 30)), refused<InvalidInput>());
    await expectLater(sync(done('a', 40 * 1440, 40 * 1440 - 25)), refused<InvalidInput>());
    await expectLater(sync(done('a', 20, 10, {'pausedMs': 3600000})), refused<InvalidInput>());
    final r = await sync({...done('a', 25, 0), 'endedAt': h.now + 20000});
    expect(r['endedAt'], lessThanOrEqualTo(h.now));
  });

  test('never more than planned, never more than four paid hours', () async {
    h.forward(min: 600);
    expect((await sync(done('a', 600, 300)))['focusedMin'], 25);
    expect((await sync(done('b', 299, 0, {'countUp': true})))['focusedMin'], 240);
    expect(await h.xpOf('focus:a') + await h.xpOf('focus:b'), lessThanOrEqualTo(Economy.focusXp(25) + Economy.focusXp(215)));
  });

  group('both sides', () {
    test('changed only on the laptop: the laptop counts', () async {
      final p = await start();
      h.forward(min: 30);
      final r = await sync(
        {...p, 'status': 'done', 'endedAt': ago(10), 'outcome': 'partly'},
        {'revision': p['revision'], 'changedAt': ago(10)},
      );
      expect((r['status'], r['focusedMin'], r['outcome']), ('done', 20, 'partly'));
    });
    test('changed only on the phone: a late laptop does not undo it', () async {
      final p = await start();
      h.forward(min: 10);
      await h.run('focus.pause');
      h.forward(min: 10);
      final r = await sync({...p, 'plannedMin': 55}, {'revision': p['revision'], 'changedAt': ago(15)});
      expect((r['status'], r['plannedMin']), ('paused', 50));
    });
    test('finished on both: the earlier finish counts and nothing is paid twice', () async {
      final p = await start();
      h.forward(min: 40);
      await h.run('focus.finish', {'outcome': 'done'});
      expect(await h.xpOf('focus:p'), Economy.focusXp(40));
      final early = {...p, 'status': 'done', 'endedAt': ago(20), 'outcome': 'partly'};
      expect((await sync(early, {'revision': p['revision'], 'changedAt': ago(20)}))['focusedMin'], 20);
      expect(await h.xpOf('focus:p'), Economy.focusXp(20));
      final late = {...p, 'status': 'done', 'endedAt': h.now, 'outcome': 'done'};
      expect((await sync(late, {'revision': p['revision'], 'changedAt': h.now}))['focusedMin'], 20);
      expect(await h.xpOf('focus:p'), Economy.focusXp(20));
    });
    test('the finish of the phone also beats a pause on the laptop', () async {
      final p = await start();
      h.forward(min: 5);
      await h.run('focus.finish');
      final r = await sync({...p, 'status': 'paused', 'pausedAt': ago(1)}, {'revision': p['revision'], 'changedAt': h.now});
      expect(r['status'], 'done');
    });
  });

  group('two sessions at the same time', () {
    test('ask, and the laptop one can replace the other', () async {
      final task = await h.make('task.create', {'title': 'Essay'});
      await h.run('focus.start', {'id': 'p', 'plannedMin': 25, 'taskId': task});
      h.forward(min: 25);
      await h.run('focus.finish');
      final mine = done('a', 20, 0);
      await expectLater(sync(mine), throwsA(isA<Conflict>().having((c) => c.id, 'id', 'p')));
      expect(await h.app.store.get<FocusSession>('a'), isNull);
      await sync(mine, {
        'replace': ['p'],
      });
      expect((await h.get<FocusSession>('p')).status, RunStatus.abandoned);
      expect((await h.xpOf('focus:p'), await h.xpOf('focus:a')), (0, Economy.focusXp(20)));
      expect((await h.get<Task>(task)).actualMin, 0);
    });
    test('one after the other is no conflict', () async {
      await start(25);
      h.forward(min: 25);
      await h.run('focus.finish');
      h.forward(min: 25);
      expect((await sync({...done('a', 25, 0), 'startedAt': ago(25) - 5000}))['status'], 'done');
    });
    test('a timer nobody answered is finished when another one runs', () async {
      await start(25);
      h.forward(min: 60);
      await sync({'id': 'a', 'status': 'running', 'startedAt': ago(10), 'plannedMin': 25});
      expect((await h.get<FocusSession>('p')).focusedMin, 25);
      expect((await h.app.store.list<FocusSession>(where: "status IN ('running','paused')")).map((s) => s.id), ['a']);
    });
  });

  test('after midnight: minutes, streak, altitude and quest belong to yesterday', () async {
    final task = await h.make('task.create', {'title': 'Essay'});
    await h.run('task.focus', {
      'ids': [task],
    });
    final q = Quest(
      id: 'q',
      kind: QuestKind.daily,
      template: 't',
      periodDay: '2026-07-15',
      endDay: '2026-07-15',
      title: 'Focus',
      args: const {'metric': 'focusMin'},
      target: 25,
      xp: 30,
    );
    await h.app.store.write(q);
    h.forward(days: 1);
    await h.run('day.roll');
    Future<DaySummary> yesterday() async => (await h.app.store.list<DaySummary>(where: 'logical_day = ?', args: ['2026-07-15'])).single;
    final before = await yesterday();
    expect((before.closed, before.qualified), (true, false));
    expect((await h.app.store.get<Quest>('q'))!.status, QuestStatus.expired);
    final low = await h.sum(LedgerKind.altitude);

    final s = done('a', 1440 - 60, 1440 - 90 + 5, {'taskId': task});
    await sync(s, {'completeTask': true});
    await sync(s, {'completeTask': true});
    final after = await yesterday();
    expect((await h.get<FocusSession>('a')).logicalDay, '2026-07-15');
    expect((await h.get<Task>(task)).completedDay, '2026-07-15');
    expect((after.qualified, after.kept), (true, 1));
    expect(await h.sum(LedgerKind.streak), 1);
    expect(await h.sum(LedgerKind.altitude), greaterThan(low));
    expect((await h.app.store.get<Quest>('q'))!.status, QuestStatus.done);
    expect(await h.xpOf('quest:q'), 30);
    final day = await h.app.store.scalar(
      "SELECT COUNT(*) FROM ledger WHERE base_key IN ('focus:a', 'task:$task') AND logical_day <> '2026-07-15'",
    );
    expect(day, 0);
  });

  test('a rule reacts to a session that just ended, not to an old one', () async {
    await h.run('rule.save', {
      'name': 'R',
      'trigger': 'focusDone',
      'action': 'createTask',
      'actionArgs': {'title': 'Stretch'},
    });
    h.forward(min: 200);
    Future<int> made() async => (await h.app.store.list<Task>(where: "title = 'Stretch'")).length;
    await sync(done('a', 180, 155));
    expect(await made(), 0);
    await sync(done('b', 26, 1));
    expect(await made(), 1);
  });

  test('deleted things do not stop the minutes', () async {
    final r = await sync(done('a', 25, 0, {'taskId': 'gone', 'bookId': 'gone'}));
    expect((r['taskId'], r['bookId'], r['focusedMin']), (null, null, 25));
  });

  test('a cancelled session leaves nothing behind', () async {
    expect(
      (await h.run('focus.sync', {
        'session': done('a', 2, 1, {'status': 'abandoned'}),
      })).value,
      isNull,
    );
    final p = await start();
    await sync({...p, 'status': 'abandoned', 'endedAt': h.now}, {'revision': p['revision']});
    expect((await h.get<FocusSession>('p')).status, RunStatus.abandoned);
  });
}
