import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/habits/habits.dart';
import 'package:apogee/domain/routines/player.dart';
import 'package:apogee/domain/sleep/sleep.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sleep plan', () {
    const p = SleepPlan(id: 's', wakeMin: 390, freeWakeMin: 480, freeDays: [6, 7], targetMin: 480, windDownMin: 45);
    test('bedtime and wind-down', () {
      final n = SleepEngine.nightFor(p, '2026-07-15', AgeBand.adult);
      expect((n.wakeMin, n.bedMin, n.windDownMin), (390, 1350, 1305));
      expect((n.bedOffset, n.windDownOffset), (-90, -135));
    });
    test('free days, with a warning above one hour', () {
      expect(SleepEngine.nightFor(p, '2026-07-18', AgeBand.adult).wakeMin, 480);
      expect(SleepEngine.freeDayWarning(p), isNotNull);
      expect(SleepEngine.freeDayWarning(p.copyWith(freeWakeMin: 450)), isNull);
    });
    test('never below the healthy minimum', () {
      expect(SleepEngine.nightFor(p.copyWith(targetMin: 300), '2026-07-15', AgeBand.adult).targetMin, 420);
      expect(SleepEngine.nightFor(p.copyWith(targetMin: 300), '2026-07-15', AgeBand.teen).targetMin, 480);
    });
    test('shift moves 15 minutes every 2 days and stops at the target', () {
      final s = p.copyWith(shiftFromMin: 480, shiftToMin: 420, shiftStartDay: '2026-07-13');
      expect(
        [for (var i = 0; i < 10; i++) SleepEngine.shiftedWake(s, Day.add('2026-07-13', i))],
        [465, 465, 450, 450, 435, 435, 420, 420, 420, 420],
      );
      expect(SleepEngine.shiftDays(480, 420), 8);
      expect(SleepEngine.isShifting(s, '2026-07-20'), isFalse);
      expect(SleepEngine.wakeMinOn(s.copyWith(wakeMin: 420), '2026-07-22'), 420);
    });
    test('held days keep the current step', () {
      final s = p.copyWith(shiftFromMin: 480, shiftToMin: 420, shiftStartDay: '2026-07-13', shiftHeldDays: 2);
      expect(SleepEngine.shiftedWake(s, '2026-07-16'), 465);
      expect(SleepEngine.shouldHold([true, false, false]), isTrue);
      expect(SleepEngine.shouldHold([false, true]), isFalse);
      expect(SleepEngine.shouldHold([false]), isFalse);
    });
    test('shift takes the short way around midnight', () {
      final s = p.copyWith(shiftFromMin: 10, shiftToMin: 1420, shiftStartDay: '2026-07-13');
      expect(SleepEngine.shiftedWake(s, '2026-07-13'), 1435);
      expect(SleepEngine.shiftedWake(s, '2026-07-16'), 1420);
    });
    test('reward needs both the plan and enough sleep', () {
      final n = SleepEngine.nightFor(p, '2026-07-15', AgeBand.adult);
      bool ok(int bed, int wake, int asleep) =>
          SleepEngine.onPlan(plan: n, bedMin: bed, wakeMin: wake, asleepMin: asleep, age: AgeBand.adult);
      expect(ok(1360, 385, 475), isTrue);
      expect(ok(1400, 390, 475), isFalse);
      expect(ok(1350, 390, 440), isFalse);
      final short = SleepEngine.nightFor(p.copyWith(targetMin: 420), '2026-07-15', AgeBand.adult);
      expect(SleepEngine.onPlan(plan: short, bedMin: short.bedMin, wakeMin: short.wakeMin, asleepMin: 415, age: AgeBand.adult), isFalse);
    });
  });

  group('sleep stats', () {
    SleepNight n(int i, int bed, int wake, [int? q]) => SleepNight('2026-07-${10 + i}', bed, wake, (wake - bed) % 1440, q);
    test('regular nights around midnight are consistent', () {
      final s = SleepStats.of([for (var i = 0; i < 6; i++) n(i, i.isEven ? 1435 : 5, 470)], 480)!;
      expect(s.consistency, greaterThan(94));
      expect(s.shortfallMin, 3 * 5 + 3 * 15);
    });
    test(
      'scattered nights are not',
      () => expect(SleepStats.of([for (var i = 0; i < 6; i++) n(i, i.isEven ? 1320 : 120, i.isEven ? 360 : 660)], 480)!.consistency, 0),
    );
    test('too few nights give no consistency', () => expect(SleepStats.of([n(0, 1380, 420)], 480)!.consistency, isNull));
    test('nothing', () => expect(SleepStats.of([], 480), isNull));
    test('persistent poor sleep', () {
      expect(SleepStats.persistentlyPoor([for (var i = 0; i < 12; i++) n(i, 0, 400, 1)]), isTrue);
      expect(SleepStats.persistentlyPoor([for (var i = 0; i < 12; i++) n(i, 0, 400, i % 2)]), isTrue);
      expect(SleepStats.persistentlyPoor([for (var i = 0; i < 12; i++) n(i, 0, 400)]), isFalse);
    });
  });

  group('habits', () {
    const start = '2026-06-01'; // Monday
    const daily = Habit(id: 'h', title: 'Read', startDay: start, type: HabitType.count, target: 20, minTarget: 1);
    final weekly = daily.copyWith(schedule: HabitSchedule.perWeek, perWeek: 3);
    Map<String, LogLevel> logs(int days, bool Function(int) done) => {
      for (var i = 0; i < days; i++)
        if (done(i)) Day.add(start, i): LogLevel.normal,
    };

    test('levels', () {
      expect(HabitEngine.levelFor(daily, 20), LogLevel.normal);
      expect(HabitEngine.levelFor(daily, 3), LogLevel.minimum);
      expect(HabitEngine.levelFor(daily, 0), LogLevel.partial);
      expect(HabitEngine.levelFor(daily.copyWith(type: HabitType.yesNo), 1), LogLevel.normal);
    });
    test('schedules', () {
      expect(HabitEngine.isScheduled(daily, '2026-05-31'), isFalse);
      expect(HabitEngine.isScheduled(daily.copyWith(schedule: HabitSchedule.days, days: [1]), '2026-06-02'), isFalse);
      expect(HabitEngine.isScheduled(weekly, '2026-06-05', weekDone: 3), isFalse);
      expect(HabitEngine.isScheduled(daily.copyWith(archivedAt: 1), '2026-06-05'), isFalse);
    });
    test('strength rises, and one miss barely moves it', () {
      final full = logs(40, (_) => true);
      final before = HabitEngine.strength(daily, full, Day.add(start, 39));
      expect(before, greaterThan(90));
      final missed = {...full}..remove(Day.add(start, 38));
      expect(before - HabitEngine.strength(daily, missed, Day.add(start, 39)), lessThan(6));
    });
    test('today is never a miss', () {
      final l = logs(10, (_) => true);
      expect(HabitEngine.strength(daily, l, Day.add(start, 10)), HabitEngine.strength(daily, l, Day.add(start, 9)));
      expect(HabitEngine.streak(daily, l, Day.add(start, 10)), 10);
    });
    test('three times a week: rest days are not misses', () {
      final l = logs(28, (i) => const [0, 2, 4].contains(i % 7));
      expect(HabitEngine.streak(weekly, l, Day.add(start, 27)), 12);
      expect(HabitEngine.successRate(weekly, l, Day.add(start, 28), 14), 1);
      final two = logs(28, (i) => const [0, 2].contains(i % 7));
      expect(HabitEngine.successRate(weekly, two, Day.add(start, 28), 14), closeTo(2 / 3, 1e-9));
      expect(HabitEngine.weekDone(l, Day.add(start, 4)), 2);
    });
    test('a weekly habit started on Friday is not marked as missed on Sunday', () {
      final h = weekly.copyWith(startDay: '2026-06-06');
      expect(HabitEngine.isMiss(h, {'2026-06-06': LogLevel.normal, '2026-06-07': LogLevel.normal}, '2026-06-07'), isFalse);
      expect(HabitEngine.isMiss(h, {}, '2026-06-07'), isTrue);
    });
    test('skipped days are neutral', () {
      final l = {...logs(10, (i) => i != 5), Day.add(start, 5): LogLevel.skipped};
      expect(HabitEngine.streak(daily, l, Day.add(start, 9)), 9);
    });
    test('adaptive targets only suggest', () {
      final low = HabitEngine.suggest(daily, logs(30, (i) => i % 3 == 0), Day.add(start, 30))!;
      expect(low.target, 14);
      final high = HabitEngine.suggest(daily, logs(30, (_) => true), Day.add(start, 30))!;
      expect(high.target, 23);
      expect(HabitEngine.suggest(daily, logs(30, (i) => i % 4 != 0), Day.add(start, 30)), isNull);
      expect(HabitEngine.suggest(daily, {}, Day.add(start, 5)), isNull);
      expect(HabitEngine.suggest(weekly, {}, Day.add(start, 30))!.perWeek, 2);
      expect(HabitEngine.suggest(daily.copyWith(type: HabitType.yesNo), {}, Day.add(start, 30)), isNull);
    });
    test('more habits only when stable', () {
      expect(HabitEngine.readyForMore([daily]), isTrue);
      expect(HabitEngine.readyForMore([daily, daily, daily]), isFalse);
      expect(HabitEngine.readyForMore(List.filled(3, daily.copyWith(strength: 70))), isTrue);
    });
  });

  group('routine player', () {
    const steps = [
      RoutineStep(id: 'a', routineId: 'r', title: 'Water', durationSec: 60),
      RoutineStep(id: 'b', routineId: 'r', title: 'Stretch', durationSec: 600, shortSec: 120),
      RoutineStep(id: 'c', routineId: 'r', title: 'Journal', durationSec: 300, optional: true),
    ];
    const run = RoutineRun(id: 'x', routineId: 'r', logicalDay: '2026-07-15', startedAt: 0, stepStartedAt: 0);
    test('remaining time comes from timestamps', () {
      expect(RoutinePlayer.remainingSec(run, steps[0], 45000), 15);
      expect(RoutinePlayer.remainingSec(run, steps[0], 3600000), -3540);
    });
    test('pause, resume, extend', () {
      var r = RoutinePlayer.pause(run, 10000);
      expect(RoutinePlayer.remainingSec(r, steps[0], 9999999), 50);
      expect(RoutinePlayer.pause(r, 20000), r);
      r = RoutinePlayer.resume(r, 100000);
      expect(RoutinePlayer.remainingSec(r, steps[0], 110000), 40);
      expect(RoutinePlayer.remainingSec(RoutinePlayer.extend(r, 60), steps[0], 110000), 100);
    });
    test('advance resets step timing and ends the run', () {
      var r = RoutinePlayer.advance(RoutinePlayer.pause(run, 5000), steps, 60000, done: true);
      expect((r.stepIndex, r.stepStartedAt, r.pausedMs, r.pausedAt, r.status), (1, 60000, 0, null, RunStatus.running));
      r = RoutinePlayer.advance(r, steps, 70000, done: false);
      r = RoutinePlayer.advance(r, steps, 80000, done: true);
      expect((r.status, r.endedAt), (RunStatus.done, 80000));
      expect(r.doneSteps, ['a', 'c']);
      expect(r.skippedSteps, ['b']);
      expect(RoutinePlayer.earned(r), isTrue);
    });
    test('skipping through earns nothing', () {
      var r = run;
      for (var i = 0; i < 3; i++) {
        r = RoutinePlayer.advance(r, steps, i, done: false);
      }
      expect(RoutinePlayer.earned(r), isFalse);
    });
    test('short version and what still fits', () {
      expect(RoutinePlayer.totalSec(steps, RunVersion.full), 960);
      expect(RoutinePlayer.totalSec(steps, RunVersion.short), 180);
      expect(RoutinePlayer.fitting(steps, 1000), RunVersion.full);
      expect(RoutinePlayer.fitting(steps, 500), RunVersion.short);
      expect(RoutinePlayer.fitting(steps, 60), isNull);
    });
  });

  group('focus timer', () {
    const s = FocusSession(id: 'f', logicalDay: '2026-07-15', startedAt: 0, plannedMin: 25);
    test('survives any gap', () {
      expect(FocusTimer.remainingSec(s, 60000), 1440);
      expect(FocusTimer.isOver(s, 25 * 60000), isTrue);
      expect(FocusTimer.focusedMin(s, 600 * 60000), 25);
      expect(FocusTimer.endsAt(s), 1500000);
    });
    test('pauses do not count', () {
      final r = FocusTimer.resume(FocusTimer.pause(s, 60000), 660000);
      expect(FocusTimer.remainingSec(r, 660000), 1440);
      expect(FocusTimer.endsAt(r), 2100000);
    });
    test('stopwatch is capped', () => expect(FocusTimer.focusedMin(s.copyWith(countUp: true), 999 * 60000), 240));
  });
}
