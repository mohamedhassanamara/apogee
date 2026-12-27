import 'package:apogee/domain/entities/entities.dart';
import 'package:apogee/domain/goals/pace.dart';
import 'package:apogee/domain/tasks/planner.dart';
import 'package:apogee/domain/time/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const mon = '2026-07-13', tue = '2026-07-14', wed = '2026-07-15';
  PlanDay day(String d, {List<Span> busy = const [], int from = 480, int to = 1260}) => PlanDay(day: d, window: Span(from, to), busy: busy);
  const planner = AutoPlanner();
  PlanResult run(List<PlanTask> t, {List<PlanDay>? days, int? now, Set<String> done = const {}}) =>
      planner.plan(tasks: t, days: days ?? [day(mon), day(tue), day(wed)], today: mon, nowMin: now, doneIds: done);

  group('spans', () {
    test('merge and subtract', () {
      expect(subtractSpans(const Span(0, 100), const [Span(10, 20), Span(15, 30), Span(90, 120)]).map((e) => (e.start, e.end)), [
        (0, 10),
        (30, 90),
      ]);
      expect(subtractSpans(const Span(0, 10), const [Span(0, 10)]), isEmpty);
    });
  });

  group('auto-plan', () {
    test('is deterministic', () {
      final t = [for (var i = 0; i < 20; i++) PlanTask(id: 't$i', title: 't$i', minutes: 20 + i * 5, priority: i % 4)];
      expect(run(t).toJson().toString(), run(t.reversed.toList()).toJson().toString());
    });
    test('never overlaps busy time, other tasks or their buffers', () {
      final busy = [const Span(600, 660), const Span(780, 900)];
      final r = run(
        [for (var i = 0; i < 30; i++) PlanTask(id: 't$i', title: '', minutes: 45)],
        days: [
          day(mon, busy: busy),
          day(tue, busy: busy),
        ],
      );
      for (final p in r.placed) {
        for (final b in busy) {
          expect(p.end + 10 <= b.start || p.start >= b.end + 10 || p.end <= b.start, isTrue);
        }
        for (final q in r.placed) {
          if (p != q && p.day == q.day) {
            expect(p.end + 10 <= q.start || q.end + 10 <= p.start, isTrue, reason: '${p.toJson()} ${q.toJson()}');
          }
        }
      }
      expect(r.unplaced, isNotEmpty);
    });
    test('leaves breathing room', () {
      final r = run(
        [for (var i = 0; i < 30; i++) PlanTask(id: 't$i', title: '', minutes: 60)],
        days: [day(mon)],
      );
      expect(r.placed.fold<int>(0, (s, p) => s + p.end - p.start), lessThanOrEqualTo((780 * 0.85).floor()));
    });
    test('due today comes before a distant one', () {
      final r = run(
        const [PlanTask(id: 'a', title: 'a', minutes: 60), PlanTask(id: 'b', title: 'b', minutes: 60, dueDay: mon)],
        days: [day(mon, from: 480, to: 560), day(tue)],
      );
      expect(r.placed.firstWhere((p) => p.taskId == 'b').day, mon);
      expect(r.placed.firstWhere((p) => p.taskId == 'a').day, tue);
    });
    test('dependencies stay in order, across days too', () {
      final r = run(const [
        PlanTask(id: 'b', title: 'b', minutes: 60, priority: 3, blockedBy: ['a']),
        PlanTask(id: 'a', title: 'a', minutes: 60),
      ]);
      final a = r.placed.firstWhere((p) => p.taskId == 'a'), b = r.placed.firstWhere((p) => p.taskId == 'b');
      expect(a.day.compareTo(b.day) < 0 || (a.day == b.day && a.end <= b.start), isTrue);
      expect(b.reason.text, 'Right after the task it waits for');
    });
    test('circular dependencies are reported, not looped', () {
      final r = run(const [
        PlanTask(id: 'a', title: 'a', blockedBy: ['b']),
        PlanTask(id: 'b', title: 'b', blockedBy: ['a']),
      ]);
      expect(r.placed, isEmpty);
      expect(r.unplaced.keys, containsAll(['a', 'b']));
    });
    test('a finished blocker does not block, an unplanned one does', () {
      const t = [
        PlanTask(id: 'b', title: 'b', blockedBy: ['x']),
      ];
      expect(run(t, done: {'x'}).placed, hasLength(1));
      expect(run(t).unplaced, contains('b'));
    });
    test('matches energy', () {
      final r = run(
        const [
          PlanTask(id: 'deep', title: '', minutes: 60, energy: Energy.high),
          PlanTask(id: 'light', title: '', minutes: 30, energy: Energy.low),
        ],
        days: [day(mon)],
      );
      expect(planner.energyAt(day(mon), r.placed.firstWhere((p) => p.taskId == 'deep').start + 30), Energy.high);
      expect(planner.energyAt(day(mon), r.placed.firstWhere((p) => p.taskId == 'light').start + 15), Energy.low);
    });
    test(
      'never plans in the past',
      () => expect(run(const [PlanTask(id: 'a', title: '')], now: 1000).placed.single.start, greaterThan(1000)),
    );
    test('says when nothing is long enough', () {
      final r = run(
        const [PlanTask(id: 'a', title: '', minutes: 300)],
        days: [
          day(mon, busy: const [Span(600, 700), Span(900, 1000)]),
        ],
      );
      expect(r.unplaced['a']!.args!['time'], '5h');
    });
    test('evening people get deep work in the evening', () {
      const p = AutoPlanner(peak: PeakTime.evening);
      final r = p.plan(
        tasks: const [PlanTask(id: 'a', title: '', minutes: 60, energy: Energy.high)],
        days: [day(mon)],
        today: mon,
      );
      expect(p.energyAt(day(mon), r.placed.single.start + 30), Energy.high);
      expect(r.placed.single.start, greaterThan(960));
    });
  });

  group('capacity', () {
    test('overbooked by, and what to move', () {
      final c = Capacity.of(
        day: day(mon, from: 540, to: 720, busy: const [Span(600, 660)]),
        tasks: const [
          PlanTask(id: 'keep', title: '', minutes: 60, focusDay: mon),
          PlanTask(id: 'due', title: '', minutes: 30, dueDay: mon),
          PlanTask(id: 'low', title: '', minutes: 45),
          PlanTask(id: 'high', title: '', minutes: 60, priority: 3),
        ],
      );
      expect((c.freeMin, c.plannedMin, c.overMin), (120, 195, 75));
      expect(c.moveIds, ['low', 'high']);
    });
    test(
      'time already passed is gone',
      () => expect(Capacity.of(day: day(mon, from: 540, to: 720), tasks: const [], nowMin: 700).freeMin, 20),
    );
  });

  group('estimates', () {
    test('needs five timed tasks', () => expect(EstimateLearning.from(List.filled(4, (estimate: 30, actual: 45))), isNull));
    test('median ignores one outlier', () {
      final e = EstimateLearning.from([...List.filled(5, (estimate: 30, actual: 42)), (estimate: 10, actual: 400)])!;
      expect((e.factor, e.samples, e.worthTelling, e.apply(60)), (1.4, 6, true, 85));
    });
    test(
      'close to reality stays silent',
      () => expect(EstimateLearning.from(List.filled(6, (estimate: 30, actual: 32)))!.worthTelling, isFalse),
    );
  });

  test('stuck after three postponements, quiet again once handled', () {
    const t = Task(id: 'a', title: 'x', postponeCount: 3);
    expect(isStuck(t), isTrue);
    expect(isStuck(t.copyWith(stuckHandledAt: 3)), isFalse);
    expect(isStuck(t.copyWith(stuckHandledAt: 3, postponeCount: 6)), isTrue);
  });

  group('goal pace', () {
    const g = Goal(id: 'g', title: 'g', startDay: '2026-01-01', deadline: '2026-04-11', targetValue: 200);
    GoalPace at(double current, String d) => GoalPace.of(g, GoalPace.progressOf(g.copyWith(currentValue: current)), d);
    test('ahead, on pace, behind, reached', () {
      expect(at(120, '2026-02-20').status, PaceStatus.ahead);
      expect(at(100, '2026-02-20').status, PaceStatus.onPace);
      expect(at(60, '2026-02-20').status, PaceStatus.behind);
      expect(at(200, '2026-02-20').status, PaceStatus.reached);
      expect(at(60, '2026-02-20').explanation.args, {'day': 50, 'total': 100, 'expected': 50, 'progress': 30});
    });
    test('no deadline', () => expect(GoalPace.of(g.copyWith(deadline: null), .3, '2026-02-01').status, PaceStatus.noDeadline));
    test('counting down works too', () {
      const w = Goal(id: 'w', title: '', startDay: mon, startValue: 90, targetValue: 80, currentValue: 85);
      expect(GoalPace.progressOf(w), 0.5);
    });
    test('milestones and tasks', () {
      expect(GoalPace.progressOf(g.copyWith(mode: GoalMode.milestones), milestones: 4, milestonesDone: 1), .25);
      expect(GoalPace.progressOf(g.copyWith(mode: GoalMode.tasks), tasks: 0), 0);
    });
  });
  test('Day helper used by planner', () => expect(Day.diff(mon, wed), 2));
}
