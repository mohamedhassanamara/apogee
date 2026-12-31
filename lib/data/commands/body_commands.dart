import 'dart:math' as math;

import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import '../../domain/sleep/sleep.dart';
import '../../domain/time/day.dart';
import '../errors.dart';
import 'commands.dart';
import 'habit_commands.dart';
import 'reward_rules.dart';
import 'task_commands.dart';

const sleepPlanId = 'sleep-plan';

Future<SleepPlan> sleepPlan(Tx tx) async =>
    await tx.store.get<SleepPlan>(sleepPlanId) ?? const SleepPlan(id: sleepPlanId, freeDays: [6, 7]);

Future<void> _scoreNight(Tx tx, SleepLog log) async {
  final plan = SleepEngine.nightFor(await sleepPlan(tx), log.logicalDay, tx.prefs.age);
  final ok = SleepEngine.onPlan(
    plan: plan,
    bedMin: tx.clock.minuteOf(log.bedAt),
    wakeMin: tx.clock.minuteOf(log.wakeAt),
    asleepMin: log.asleepMin,
    age: tx.prefs.age,
  );
  await pay(tx, 'sleep:${log.logicalDay}', ok ? Economy.sleepOnPlan : 0, day: log.logicalDay, reason: 'sleep', refId: log.id);
  tx.touchedDays.add(log.logicalDay);
}

/// Stores one night. The night belongs to the day the user woke up on.
Future<void> _saveNight(
  Tx tx, {
  required int bedAt,
  required int wakeAt,
  required int asleepMin,
  required DataSource source,
  String? externalId,
  int? quality,
}) async {
  if (wakeAt <= bedAt || wakeAt - bedAt > 20 * 3600000 || asleepMin > (wakeAt - bedAt) ~/ 60000 + 1 || asleepMin < 10) {
    throw const InvalidInput('Check the times of this night', 'wakeAt');
  }
  if (wakeAt > tx.now + 60000) throw const InvalidInput('This night is not over yet', 'wakeAt');
  // Waking at 03:30 still opens the coming day.
  final l = tx.clock.local(wakeAt);
  final day = Day.ymd(l.year, l.month, l.day);
  final old = (await tx.store.list<SleepLog>(where: 'logical_day = ?', args: [day])).firstOrNull;
  if (old != null && source != DataSource.manual) {
    // Manual entries always win. Among imported ones the longer night replaces naps and partial records.
    if (old.source == DataSource.manual || (old.externalId != externalId && old.asleepMin >= asleepMin)) return;
  }
  final log = await tx.put(
    (old ?? SleepLog(id: tx.newId(), logicalDay: day, bedAt: bedAt, wakeAt: wakeAt, asleepMin: asleepMin)).copyWith(
      bedAt: bedAt,
      wakeAt: wakeAt,
      asleepMin: asleepMin,
      source: source,
      externalId: externalId,
      quality: quality ?? old?.quality, //
    ),
  );
  await _scoreNight(tx, log);
}

Future<CheckIn> _checkIn(Tx tx, CheckInKind kind, CheckIn Function(CheckIn) edit) async {
  final old = (await tx.store.list<CheckIn>(where: 'logical_day = ? AND kind = ?', args: [tx.today, kind.name], deleted: true)).firstOrNull;
  return tx.put(edit(old ?? CheckIn(id: '${tx.today}:${kind.name}', logicalDay: tx.today, kind: kind)).copyWith(deletedAt: null));
}

Future<DaySummary> daySummary(Tx tx, String day) async =>
    (await tx.store.list<DaySummary>(where: 'logical_day = ?', args: [day])).firstOrNull ?? DaySummary(id: 'day-$day', logicalDay: day);

void registerBody(Map<String, CommandSpec> r) {
  r['sleep.plan'] = CommandSpec((tx, a) async {
    final p = await sleepPlan(tx);
    final d = a.map('data');
    int clock(String k, int old) => d[k] == null ? old : Args(d).integer(k, min: 0, max: 1439);
    final target = d['targetMin'] == null ? p.targetMin : Args(d).integer('targetMin', min: 0, max: 1440);
    final n = await tx.put(
      p.copyWith(
        wakeMin: clock('wakeMin', p.wakeMin),
        freeWakeMin: clock('freeWakeMin', p.freeWakeMin),
        freeDays: d['freeDays'] == null ? null : rInts(d['freeDays']).where((e) => e >= 1 && e <= 7).toList(),
        // Requests below the healthy minimum are raised to it.
        targetMin: safeTarget(target, tx.prefs.age),
        windDownMin: d['windDownMin'] == null ? null : Args(d).integer('windDownMin', min: 0, max: 180),
        alarmOn: d['alarmOn'] as bool?,
        wakeCheck: Args(d).optChoice('wakeCheck', WakeCheck.values),
      ),
    );
    tx.say('Sleep plan saved');
    return n.toJson();
  });
  r['sleep.shift'] = CommandSpec((tx, a) async {
    final p = await sleepPlan(tx);
    final to = a.integer('toMin', min: 0, max: 1439);
    if (clockDelta(p.wakeMin, to) == 0) throw const InvalidInput('This is already your wake time', 'toMin');
    await tx.put(
      p.copyWith(
        shiftFromMin: SleepEngine.wakeMinOn(p, tx.today),
        shiftToMin: to,
        shiftStartDay: Day.add(tx.today, 1),
        shiftHeldDays: 0,
        wakeMin: to,
      ),
    );
    tx.say('Shift plan started');
    return null;
  });
  r['sleep.stopShift'] = CommandSpec((tx, a) async {
    final p = await sleepPlan(tx);
    if (p.shiftStartDay == null) return null;
    final now = SleepEngine.shiftedWake(p, tx.today);
    await tx.put(p.copyWith(wakeMin: now, shiftFromMin: null, shiftToMin: null, shiftStartDay: null, shiftHeldDays: 0));
    tx.say('Shift plan stopped, your current wake time stays');
    return null;
  });
  r['sleep.log'] = CommandSpec((tx, a) async {
    final bed = a.integer('bedAt', min: 0), wake = a.integer('wakeAt', min: 0);
    await _saveNight(
      tx,
      bedAt: bed,
      wakeAt: wake,
      asleepMin: a.optInt('asleepMin') ?? (wake - bed) ~/ 60000,
      source: DataSource.manual,
      quality: a.optInt('quality', min: 1, max: 5),
    );
    tx.say('Night saved');
    return null;
  });
  r['sleep.import'] = CommandSpec((tx, a) async {
    tx.undoable = false;
    for (final n in a.maps('nights')) {
      final x = Args(n);
      try {
        await _saveNight(
          tx,
          bedAt: x.integer('bedAt'),
          wakeAt: x.integer('wakeAt'),
          asleepMin: x.integer('asleepMin'),
          source: DataSource.health,
          externalId: x.optStr('externalId'),
        );
      } on InvalidInput {
        continue; // One broken record must not stop the import.
      }
    }
    return null;
  }, laptop: false);

  // ---- workouts -------------------------------------------------------------------------------
  r['workout.log'] = CommandSpec((tx, a) async {
    final minutes = a.integer('minutes', min: 1, max: 1440);
    final end = a.optInt('endedAt') ?? tx.now;
    if (end > tx.now + 60000) throw const InvalidInput('This is in the future', 'endedAt');
    final start = end - minutes * 60000;
    final w = await tx.put(
      Workout(
        id: a.optStr('id') ?? tx.newId(),
        logicalDay: tx.clock.dayOf(start),
        kind: a.optStr('kind', max: 60) ?? 'workout',
        startedAt: start,
        endedAt: end,
        minutes: minutes, //
        effort: a.optInt('effort', min: 1, max: 5),
        notes: a.optStr('notes') ?? '',
      ),
    );
    tx.touchedDays.add(w.logicalDay);
    await syncSourceHabits(tx, HabitSource.workout, w.logicalDay);
    tx.say('Workout saved');
    return w.toJson();
  });
  r['workout.import'] = CommandSpec((tx, a) async {
    tx.undoable = false;
    final days = <String>{};
    for (final n in a.maps('workouts')) {
      final x = Args(n);
      final ext = x.str('externalId'), start = x.integer('startedAt'), end = x.integer('endedAt');
      if (end <= start || end - start > 24 * 3600000) continue;
      if (await tx.store.scalar('SELECT COUNT(*) FROM workouts WHERE external_id = ?', [ext]) > 0) continue;
      final kind = x.optStr('kind') ?? 'workout';
      // The same session logged by hand or by a second app overlaps in time: link it instead of adding it.
      final twin = (await tx.store.list<Workout>(where: 'started_at < ? AND ended_at > ?', args: [end + 300000, start - 300000])).where((
        w,
      ) {
        final overlap = math.min(w.endedAt, end) - math.max(w.startedAt, start);
        return overlap >= 0.3 * math.min(w.endedAt - w.startedAt, end - start);
      }).firstOrNull;
      if (twin != null) {
        if (twin.externalId == null) await tx.put(twin.copyWith(externalId: ext));
        continue;
      }
      final w = await tx.put(
        Workout(
          id: tx.newId(),
          logicalDay: tx.clock.dayOf(start),
          kind: kind,
          startedAt: start,
          endedAt: end,
          minutes: (end - start) ~/ 60000,
          source: DataSource.health,
          externalId: ext,
        ),
      );
      days.add(w.logicalDay);
    }
    for (final d in days) {
      tx.touchedDays.add(d);
      await syncSourceHabits(tx, HabitSource.workout, d);
    }
    return days.length;
  }, laptop: false);

  // ---- check-ins ------------------------------------------------------------------------------
  r['checkin.morning'] = CommandSpec((tx, a) async {
    await _checkIn(tx, CheckInKind.morning, (c) => c.copyWith(energy: a.optInt('energy', min: 1, max: 5)));
    if (a.raw['priorities'] != null) await setFocus(tx, a.strings('priorities', max: 20), tx.today);
    if (a.raw.containsKey('frog')) await setFrog(tx, a.optStr('frog'), tx.today);
    tx
      ..say('Day started')
      ..emit('launch');
    return null;
  });
  r['checkin.evening'] = CommandSpec((tx, a) async {
    final next = a.optStr('nextTaskId');
    if (next != null) {
      final t = await tx.need<Task>(next);
      if (t.status != TaskStatus.done) {
        final tomorrow = Day.add(tx.today, 1);
        await setFocus(tx, [next], tomorrow);
        await setFrog(tx, next, tomorrow);
        await prepareTask(tx, next, step: a.optStr('step', max: 300), cue: a.optStr('cue', max: 200));
      }
    }
    await _checkIn(
      tx,
      CheckInKind.evening,
      (c) =>
          c.copyWith(note: a.optStr('note', max: 2000) ?? c.note, nextTaskId: next, energy: a.optInt('energy', min: 1, max: 5) ?? c.energy),
    );
    tx
      ..say('Day closed')
      ..emit('landing');
    return null;
  });

  r['day.lowPower'] = CommandSpec((tx, a) async {
    final on = a.flag('on', or: true);
    final s = await daySummary(tx, tx.today);
    if (on && !s.lowPower) {
      final used = await tx.store.scalar(
        'SELECT COUNT(*) FROM day_summaries WHERE low_power = 1 AND logical_day >= ? AND logical_day <> ?',
        [Day.weekStart(tx.today), tx.today],
      );
      if (used >= Economy.lowPowerPerWeek) throw const NotAllowed('You already used 2 low-power days this week.');
    }
    await tx.put(s.copyWith(lowPower: on));
    tx.touchedDays.add(tx.today);
    tx.say(on ? 'Low-power day on' : 'Back to a normal day');
    return null;
  });

  r['review.save'] = CommandSpec((tx, a) async {
    final week = a.day('weekStart');
    if (Day.weekday(week) != 1) throw const InvalidInput('weekStart must be a Monday', 'weekStart');
    final old =
        (await tx.store.list<Review>(where: 'week_start = ?', args: [week], deleted: true)).firstOrNull ??
        Review(id: 'review-$week', weekStart: week);
    final done = a.flag('complete', or: true);
    await tx.put(
      old.copyWith(
        wins: a.optStr('wins'),
        misses: a.optStr('misses'),
        change: a.optStr('change'),
        nextFocus: a.optStr('nextFocus'),
        completedAt: done ? old.completedAt ?? tx.now : old.completedAt,
        deletedAt: null, //
      ),
    );
    // Reviewing pays once per week and only when something was written.
    final written = [
      a.optStr('wins'),
      a.optStr('misses'),
      a.optStr('change'),
      a.optStr('nextFocus'),
    ].any((s) => (s ?? '').trim().length >= 3);
    if (done && written) await pay(tx, 'review:$week', Economy.weeklyReview, reason: 'review');
    tx.say(done ? 'Weekly review done' : 'Review draft saved');
    return null;
  });
}
