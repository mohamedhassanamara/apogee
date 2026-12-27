import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/game/achievements.dart';
import 'package:apogee/domain/game/economy.dart';
import 'package:apogee/domain/game/quests.dart';
import 'package:apogee/domain/game/streak.dart';
import 'package:apogee/domain/insights/insights.dart';
import 'package:apogee/domain/msg.dart';
import 'package:apogee/domain/notify/planner.dart';
import 'package:apogee/domain/screentime/screentime.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

const d0 = '2026-01-05';
String d(int i) => Day.add(d0, i);

void main() {
  StreakResult replay(String pattern) => StreakEngine.replay(
    qualified: {
      for (var i = 0; i < pattern.length; i++)
        if (pattern[i] == 'x') d(i),
    },
    firstDay: d0,
    today: d(pattern.length - 1),
  );

  group('streak', () {
    test('counts days, today open is not a miss', () {
      expect(replay('xxx').state.current, 3);
      expect(replay('xxx.').state.current, 3);
    });
    test('a shield every 7 days, two at most', () {
      expect(replay('x' * 6).state.shields, 0);
      expect(replay('x' * 7).state.shields, 1);
      expect(replay('x' * 28).state.shields, 2);
    });
    test('shields are used automatically', () {
      final r = replay('${'x' * 7}.x.');
      expect((r.state.current, r.state.shields), (8, 0));
      expect(r.events.where((e) => e.kind == StreakEventKind.shieldUsed).single.day, d(7));
    });
    test('break, then a comeback restores half', () {
      final b = replay('xxxxxx.x');
      expect((b.state.current, b.state.comebackActive, b.state.comebackDone, b.state.comebackReward), (1, true, 1, 3));
      final r = replay('xxxxxx.xxx');
      expect((r.state.current, r.state.longest, r.state.comebackActive), (6, 6, false));
    });
    test('failing the comeback restarts it but keeps what can be restored', () {
      expect(replay('xxxxxx.xx.xxx').state.current, 6);
    });
    test('comeback expires, longest stays', () {
      final r = replay('xxxxxx${'.' * 25}xxx');
      expect((r.state.current, r.state.longest), (3, 6));
    });
    test('sum of events equals the streak for any history', () {
      for (var seed = 1; seed < 400; seed++) {
        final p = [for (var i = 0; i < 60; i++) (seed * 7919 + i * i * 31 + i * seed) % 5 > 1 ? 'x' : '.'].join();
        final r = replay(p);
        final sum = r.events
            .where((e) => e.kind != StreakEventKind.shieldEarned && e.kind != StreakEventKind.shieldUsed)
            .fold(0, (s, e) => s + e.amount);
        final shields = r.events
            .where((e) => e.kind == StreakEventKind.shieldEarned || e.kind == StreakEventKind.shieldUsed)
            .fold(0, (s, e) => s + e.amount);
        expect((sum, shields), (r.state.current, r.state.shields), reason: p);
        expect(r.events.map((e) => e.sourceKey).toSet().length, r.events.length);
      }
    });
    test('what qualifies', () {
      expect(StreakEngine.qualifies(priorities: 1, habits: 0), isTrue);
      expect(StreakEngine.qualifies(priorities: 0, habits: 1), isFalse);
      expect(StreakEngine.qualifies(priorities: 0, habits: 2), isTrue);
    });
  });

  group('economy', () {
    test('task XP follows the estimate', () => expect([5, null, 30, 60, 120, 600].map(Economy.taskXp), [5, 7, 8, 12, 20, 20]));
    test('levels and ranks are monotonic', () {
      for (var i = 1; i < 21; i++) {
        expect(Economy.divisionThreshold(i), greaterThan(Economy.divisionThreshold(i - 1)));
      }
      expect(Economy.levelOf(0), 1);
      expect(Economy.levelOf(80), 2);
      final r = Economy.rankOf(1 << 30, 7);
      expect((r.rank, r.division, r.to, r.progress(1 << 30)), (6, 3, null, 1.0));
      expect(Economy.rankOf(0, 7).index, 0);
    });
    test('altitude never loses more than 5% nor falls below a milestone', () {
      expect(Economy.altitudeDelta(current: 400, highest: 400, qualified: false, kept: 0, commitments: 5), -20);
      expect(Economy.altitudeDelta(current: 362, highest: 420, qualified: false, kept: 0, commitments: 5), -2);
      expect(Economy.altitudeDelta(current: 360, highest: 420, qualified: false, kept: 0, commitments: 0), 0);
      expect(Economy.altitudeDelta(current: 400, highest: 400, qualified: true, kept: 4, commitments: 4), 8);
      expect(Economy.altitudeDelta(current: 400, highest: 400, qualified: true, kept: 1, commitments: 4, lowPower: true), 2);
    });
    test(
      'module levels',
      () => expect([0, 11, 12, 45, 110, 220, 999].map((p) => Economy.moduleLevel(p.toDouble())), [1, 1, 2, 3, 4, 5, 5]),
    );
  });

  group('quests', () {
    const full = QuestContext(
      prioritiesToday: 3,
      habitsDue: [
        Habit(id: 'a', title: 'Read', startDay: d0),
        Habit(id: 'b', title: 'Walk', startDay: d0),
      ],
      focusAvgMin: 50,
      readingBook: true,
      oldTasks: 5,
      inbox: 4,
      routinesToday: 1,
      hasBudget: true,
    );
    test('three different daily quests, stable for a day', () {
      for (var i = 0; i < 60; i++) {
        final q = QuestMaker.daily(full, d(i));
        expect(q, hasLength(3));
        expect(q.map((e) => e.metric).toSet(), hasLength(3));
        expect(q.map((e) => e.template), QuestMaker.daily(full, d(i)).map((e) => e.template));
      }
    });
    test('a new user still gets three achievable quests', () => expect(QuestMaker.daily(const QuestContext(), d0), hasLength(3)));
    test('no exercise unless planned, nothing heavy on low energy', () {
      for (var i = 0; i < 80; i++) {
        final q = QuestMaker.daily(const QuestContext(prioritiesToday: 3, lowEnergy: true), d(i));
        expect(q.any((e) => e.metric == Metric.workouts || e.template == 'focus'), isFalse);
        for (final e in q.where((e) => e.metric == Metric.priorities)) {
          expect(e.target, 1);
        }
      }
    });
    test('bosses', () {
      expect(QuestMaker.boss(const QuestContext(baselineDailyMin: 120)).template, 'drift');
      expect(QuestMaker.boss(const QuestContext(baselineDailyMin: 120)).target, 126);
      expect(QuestMaker.boss(const QuestContext(oldTasks: 1)).target, 3);
      expect(QuestMaker.weekly(full, d0).kind, QuestKind.weekly);
    });
    test('achievements: at least 40, unique, some hidden', () {
      expect(achievements.length, greaterThanOrEqualTo(40));
      expect(achievements.map((a) => a.key).toSet().length, achievements.length);
      expect(achievements.where((a) => a.hidden).length, greaterThanOrEqualTo(3));
    });
  });

  group('screen time', () {
    int min(int m) => m * 60000;
    bool ok(int m, int at, [List<UsageSample> prev = const []]) =>
        ScreenTimeEngine.isPlausible(UsageSample(m, min(at)), dayStart: 0, accepted: prev);
    test('impossible samples are rejected', () {
      expect(ok(60, 10), isFalse);
      expect(ok(5, 10), isTrue);
      expect(ok(5, -10), isFalse);
      expect(ok(30, 100, [UsageSample(5, min(95))]), isFalse);
    });
    test('duplicates and out-of-order delivery', () {
      expect(ok(5, 20, [UsageSample(5, min(10))]), isFalse);
      expect(ok(10, 61, [UsageSample(15, min(60))]), isTrue);
      expect(ok(5, 200, [UsageSample(15, min(60))]), isFalse);
      expect(ScreenTimeEngine.estimate([const UsageSample(15, 1), const UsageSample(10, 2)]), 15);
    });
    test('ladder rises and stays small', () {
      final l = ScreenTimeEngine.ladder;
      expect(l.toSet().length, l.length);
      expect(l.length, lessThan(30));
      expect([...l]..sort(), l);
    });
    test('baseline needs a full week', () {
      expect(ScreenTimeEngine.baseline([60, 60, 60, 60, 60], daysElapsed: 5), isNull);
      expect(ScreenTimeEngine.baseline([60, 60], daysElapsed: 9), isNull);
      expect(ScreenTimeEngine.baseline([70, 70, 70, 70, 70, 0, 70, 999], daysElapsed: 8), 60);
    });
    test('reduction is gradual and stops at the goal', () {
      final p = ScreenTimeEngine.reductionPlan(120, 45);
      expect(p.last, 45);
      var prev = 120.0;
      for (final v in p.take(p.length - 1)) {
        expect((prev - v) / prev, inInclusiveRange(0.05, 0.16));
        prev = v.toDouble();
      }
      expect(ScreenTimeEngine.nextLimit(20, 30), 30);
    });
    test(
      'reclaimed is never negative',
      () =>
          expect([ScreenTimeEngine.reclaimed(60, 90), ScreenTimeEngine.reclaimed(60, 20), ScreenTimeEngine.reclaimed(null, 5)], [0, 40, 0]),
    );
  });

  group('honest insights', () {
    Map<String, bool> cond(int n, int k) => {for (var i = 0; i < n; i++) d(i): i < k};
    test('needs 14 days and 5 on each side', () {
      Map<String, double> m(int n) => {for (var i = 0; i < n; i++) d(i): 1};
      expect(Comparison.of(cond(13, 6), m(13)), isNull);
      expect(Comparison.of(cond(20, 4), m(20)), isNull);
      expect(Comparison.of(cond(14, 5), m(14)), isNotNull);
    });
    test('ratio', () {
      final c = Comparison.of(cond(20, 10), {for (var i = 0; i < 20; i++) d(i): i < 10 ? 4 : 2})!;
      expect((c.ratio, c.sample, c.notable), (2.0, 20, true));
    });
    test('correlation wording', () {
      final a = {for (var i = 0; i < 20; i++) d(i): i.toDouble()};
      final up = Link.between(a, {for (var i = 0; i < 20; i++) d(i): i * i * 1.0})!;
      expect(up.r, closeTo(1, 1e-9));
      expect(up.strength, LinkStrength.strong);
      expect(up.describe('Sleep', 'focus').text, contains('linked with'));
      expect(Link.between(a, {for (var i = 0; i < 20; i++) d(i): 3})?.r, isNull);
      expect(Link.between({d0: 1}, {d0: 1}), isNull);
      expect(Link.between(a, {for (var i = 0; i < 20; i++) d(i): (i * 7919 % 13).toDouble()})!.strength.index, lessThan(2));
    });
  });

  group('notifications', () {
    final clock = LogicalClock(tz.UTC);
    int at(int day, int m) => clock.at(d(day), m);
    final planner = NotificationPlanner(clock: clock);
    NoteCandidate n(String k, int t, {int p = 1, bool alarm = false}) =>
        NoteCandidate(key: k, at: t, title: Msg(k), priority: p, isAlarm: alarm);
    bool quiet(int ms) => clock.minuteOf(ms) >= 1320 || clock.minuteOf(ms) < 420;
    test('daily maximum keeps the most important', () {
      final r = planner.plan(
        [for (var i = 0; i < 12; i++) n('$i', at(0, 480 + i * 30), p: i == 11 ? 3 : 1)],
        now: at(0, 430),
        isQuiet: quiet,
      );
      expect(r, hasLength(6));
      expect(r.last.lead.key, '11');
    });
    test('close reminders merge', () {
      final r = planner.plan([n('a', at(0, 600)), n('b', at(0, 605)), n('c', at(0, 640))], now: at(0, 430), isQuiet: quiet);
      expect(r.map((e) => e.items.length), [2, 1]);
      expect(r.first.merged, isTrue);
    });
    test('quiet hours, focus and past are silent, alarms are not', () {
      final r = planner.plan(
        [n('night', at(0, 1400)), n('focus', at(0, 600)), n('past', at(0, 440)), n('alarm', at(1, 390), alarm: true)],
        now: at(0, 450),
        isQuiet: quiet,
        focus: (at(0, 590), at(0, 620)),
      );
      expect(r.map((e) => e.lead.key), ['alarm']);
    });
    test('ignored five times: silent and up for review', () {
      expect(planner.plan([n('a', at(0, 600))], now: at(0, 430), isQuiet: quiet, ignored: {'a': 5}), isEmpty);
      expect(planner.needsReview({'a': 5, 'b': 4}), ['a']);
    });
    test('stays under the system limit', () {
      final r = planner.plan(
        [
          for (var day = 0; day < 30; day++)
            for (var i = 0; i < 6; i++) n('$day$i', at(day, 500 + i * 60)),
        ],
        now: at(0, 430),
        isQuiet: quiet,
      );
      expect(r, hasLength(60));
    });
    test(
      'already sent today counts',
      () => expect(planner.plan([n('a', at(0, 600))], now: at(0, 430), isQuiet: quiet, sentToday: {d0: 6}), isEmpty),
    );
  });
}
