import 'dart:math';

import 'package:apogee/domain/game/economy.dart';
import 'package:apogee/domain/game/streak.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

/// What a person does on one day, before caps.
class Did {
  Did({
    this.priorities = 0,
    this.tasks = const [],
    this.instant = 0,
    this.habits = 0,
    this.minimums = 0,
    this.routines = 0,
    this.shortRoutines = 0,
    this.focusMin = 0,
    this.sleep = false,
    this.budget = false,
    this.review = false,
    this.planned = 6,
  });
  final int priorities, instant, habits, minimums, routines, shortRoutines, focusMin, planned;
  final List<int> tasks;
  final bool sleep, budget, review;
  int get kept => min(planned, priorities + habits + minimums + routines + shortRoutines);
}

class Sim {
  int xp = 0;
  int altitude = Economy.startAltitude, highest = Economy.startAltitude;
  final xpAt = <int>[], altitudeAt = <int>[];
  final qualified = <String>{};

  void run(int days, Did Function(int day, Random r) act, {int seed = 7}) {
    final r = Random(seed);
    for (var i = 0; i < days; i++) {
      final x = act(i, r);
      final paid = x.tasks.take(Economy.paidTasksPerDay).fold<int>(0, (s, e) => s + Economy.taskXp(e));
      var day =
          x.priorities * Economy.priorityTask +
          (x.priorities > 0 ? Economy.frogTask - Economy.priorityTask : 0) +
          paid +
          min(x.instant, max(0, Economy.paidTasksPerDay - x.tasks.length)) * Economy.instantTask;
      day +=
          x.habits * Economy.habitNormal +
          x.minimums * Economy.habitMinimum +
          x.routines * Economy.routineFull +
          x.shortRoutines * Economy.routineShort;
      day += Economy.focusXp(min(x.focusMin, Economy.paidFocusMinPerDay));
      if (x.sleep) day += Economy.sleepOnPlan;
      if (x.budget) day += Economy.underBudget;
      if (x.review) day += Economy.weeklyReview;
      xp += day;
      final q = StreakEngine.qualifies(priorities: x.priorities, habits: x.habits + x.minimums);
      if (q) qualified.add(Day.add('2026-01-05', i));
      altitude += Economy.altitudeDelta(current: altitude, highest: highest, qualified: q, kept: x.kept, commitments: x.planned);
      highest = max(highest, altitude);
      xpAt.add(xp);
      altitudeAt.add(altitude);
    }
  }

  int reached(int rank) => xpAt.indexWhere((x) => x >= Economy.divisionThreshold(rank * Economy.divisions));
}

void main() {
  bool p(Random r, double c) => r.nextDouble() < c;
  Did steady(int i, Random r) => Did(
    priorities: 2 + (p(r, .5) ? 1 : 0),
    tasks: List.filled(3, 30),
    habits: 3,
    routines: 1,
    focusMin: 75,
    sleep: p(r, .7),
    budget: p(r, .7),
    review: i % 7 == 6,
  );
  Did average(int i, Random r) => p(r, .2)
      ? Did()
      : Did(
          priorities: p(r, .85) ? 1 + (p(r, .4) ? 1 : 0) : 0,
          tasks: List.filled(2, 25),
          habits: p(r, .8) ? 2 : 1,
          routines: p(r, .5) ? 1 : 0,
          focusMin: p(r, .6) ? 50 : 0,
          sleep: p(r, .35),
          budget: p(r, .45),
          review: i % 7 == 6 && p(r, .5),
        );
  Did weekend(int i, Random r) => i % 7 >= 5 ? steady(i, r) : Did();
  Did burst(int i, Random r) =>
      i < 30 ? Did(priorities: 3, tasks: List.filled(8, 45), habits: 5, routines: 2, focusMin: 200, sleep: true, budget: true) : Did();
  // Creates and ticks fake tasks, leaves a timer running, taps minimum habits. No real priorities or sleep.
  Did cheater(int i, Random r) => Did(instant: 200, minimums: 3, focusMin: 240, planned: 3);

  Sim sim(Did Function(int, Random) f, {int seed = 7}) => Sim()..run(180, f, seed: seed);

  test('average user reaches Navigator in 6 to 8 weeks', () {
    // 40 different lives with the same habits: the typical one is in range, and luck alone never moves it far out.
    final weeks = [for (var seed = 1; seed <= 40; seed++) sim(average, seed: seed).reached(2) / 7]..sort();
    // ignore: avoid_print
    print('navigator weeks: min=${weeks.first} median=${weeks[20]} max=${weeks.last}');
    expect(weeks[20], inInclusiveRange(6, 8));
    expect(weeks.where((w) => w >= 6 && w <= 8).length, greaterThanOrEqualTo(32));
    expect(weeks.first, greaterThan(5));
    expect(weeks.last, lessThan(9));
  });

  test('cheater gains clearly less than the steady user', () {
    expect(sim(cheater).xp, lessThan(sim(steady).xp * 0.75));
  });

  test('order of outcomes is fair', () {
    final s = sim(steady), a = sim(average), w = sim(weekend), b = sim(burst);
    expect(s.xp, greaterThan(a.xp));
    expect(a.xp, greaterThan(w.xp));
    expect(a.xp, greaterThan(b.xp));
    expect(s.altitude, greaterThan(a.altitude));
    expect(s.reached(6), anyOf(-1, greaterThan(150)));
  });

  test('burst then quit keeps its rank and most of its height', () {
    final b = sim(burst);
    expect(b.xpAt[29], b.xp);
    expect(b.altitude, greaterThanOrEqualTo(Economy.milestoneFloor(b.highest)));
  });

  test('back after 2 weeks away: recovered within a week', () {
    for (final before in [20, 40, 90, 150]) {
      final s = Sim()..run(before, steady);
      final height = s.altitude;
      s.run(14, (_, _) => Did());
      expect(s.altitude, greaterThan(height * 0.75));
      s.run(7, steady);
      expect(s.altitude, greaterThanOrEqualTo(height * 0.97), reason: 'after $before days');
    }
  });

  test('prints the outcome table', () {
    // ignore: avoid_print
    print(
      [
        for (final (n, f) in [('steady', steady), ('average', average), ('weekend', weekend), ('burst', burst), ('cheater', cheater)])
          '$n xp=${sim(f).xp} rank=${Economy.rankOf(sim(f).xp, 7).rank} alt=${sim(f).altitude} nav=${(sim(f).reached(2) / 7).toStringAsFixed(1)}w',
      ].join('\n'),
    );
  });

  test('no single day costs more than 5%', () {
    for (final f in [steady, average, weekend, burst, cheater]) {
      final a = sim(f).altitudeAt;
      for (var i = 1; i < a.length; i++) {
        expect(a[i], greaterThanOrEqualTo((a[i - 1] * 0.95).floor()));
      }
    }
  });
}
