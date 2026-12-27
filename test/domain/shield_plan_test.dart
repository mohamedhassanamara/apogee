import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/screentime/screentime.dart';
import 'package:apogee/domain/screentime/shield_plan.dart';
import 'package:apogee/domain/sleep/sleep.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const sleep = SleepPlan(id: 's', wakeMin: 420, freeWakeMin: 480, freeDays: [6, 7], targetMin: 480, windDownMin: 45);
  List<BlockPeriod> plan(SleepPlan s, {bool wind = true, bool morning = true, List<BlockPeriod> custom = const []}) =>
      ShieldPlanner.periods(sleep: s, age: AgeBand.adult, today: '2026-07-15', windDown: wind, morning: morning, custom: custom);

  test('wind-down starts the evening before, mornings on the day itself', () {
    final p = plan(sleep);
    expect(p, hasLength(4));
    final work = p.firstWhere((x) => x.startMin == 22 * 60 + 15);
    // Sunday to Thursday evening lead to a working morning.
    expect(work.days, [1, 2, 3, 4, 7]);
    expect(work.endMin, 420);
    final free = p.firstWhere((x) => x.startMin == 480);
    expect(free.endMin, 510);
    expect(free.days, [6, 7]);
  });

  test('a wind-down after midnight begins on the next weekday', () {
    final p = plan(const SleepPlan(id: 's', wakeMin: 600, freeWakeMin: 600, targetMin: 480, windDownMin: 45), morning: false);
    expect((p.single.startMin, p.single.days.length), (75, 7));
  });

  test('never more than iOS can watch, and tonight is always there', () {
    const shift = SleepPlan(
      id: 's',
      wakeMin: 420,
      targetMin: 480,
      windDownMin: 45,
      shiftFromMin: 600,
      shiftToMin: 420,
      shiftStartDay: '2026-07-14',
    );
    final custom = [
      for (var i = 0; i < 3; i++) BlockPeriod('c$i', 'Lunch', 700 + i, 760, const [1]),
    ];
    final p = plan(shift, custom: custom);
    expect(p.length, lessThanOrEqualTo(ShieldPlanner.maxPeriods));
    expect(p.map((x) => x.id), containsAll(['windDown0', 'morning0', 'c0', 'c2']));
    expect(p.every((x) => x.length >= ShieldPlanner.minPeriod), isTrue);
  });

  test('periods from outside are checked', () {
    Map<String, Object?> j(int a, int b, List<Object?> d) => {'id': 'x', 'title': 'L', 'startMin': a, 'endMin': b, 'days': d};
    expect(BlockPeriod.parse(j(700, 710, [1])), isNull);
    expect(BlockPeriod.parse(j(700, 760, [9])), isNull);
    expect(BlockPeriod.parse(j(1430, 20, [1]))!.length, 30);
    expect(BlockPeriod.parse('x'), isNull);
  });

  test('after monitoring starts again only the highest threshold of the burst counts', () {
    final out = ScreenTimeEngine.collapse(const [
      RawSample('a', 5, 1000, fresh: true),
      RawSample('a', 40, 1200, fresh: true),
      RawSample('b', 5, 1300),
      RawSample('a', 20, 1100, fresh: true),
      RawSample('a', 45, 400000),
    ]);
    expect([for (final s in out.where((s) => s.groupId == 'a')) s.minutes], [40, 45]);
    expect(out.where((s) => s.groupId == 'b').single.minutes, 5);
  });

  test('one small step a week, never below the goal', () {
    int? next(double? b, int? l, int? days) => ScreenTimeEngine.proposal(baseline: b, limit: l, goal: 30, daysSinceStep: days);
    expect(next(null, null, null), isNull);
    expect(next(100, null, null), 90);
    expect(next(100, 90, 3), isNull);
    expect(next(100, 90, 7), 80);
    expect(next(100, 35, 7), 30);
    expect(next(100, 30, 30), isNull);
  });
}
