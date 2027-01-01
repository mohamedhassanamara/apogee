import 'dart:math' as math;

import '../../domain/content/world.dart';
import '../../domain/automation/rules.dart';
import '../../domain/entities/entities.dart';
import '../../domain/game/achievements.dart';
import '../../domain/game/economy.dart';
import '../../domain/game/quests.dart';
import '../../domain/game/streak.dart';
import '../../domain/goals/pace.dart';
import '../../domain/habits/habits.dart';
import '../../domain/insights/facts.dart';
import '../../domain/msg.dart';
import '../../domain/routines/player.dart';
import '../../domain/sleep/sleep.dart';
import '../../domain/tasks/planner.dart';
import '../../domain/time/day.dart';
import '../commands/body_commands.dart' show sleepPlanId;
import '../commands/commands.dart';
import '../commands/derive.dart' show streakState;
import '../commands/game_commands.dart' show routineOn;
import '../settings.dart';
import '../store.dart';

/// One item on a day's timeline.
class Slot {
  const Slot({
    required this.kind,
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.task,
    this.routine,
    this.block,
    this.fixed = false,
  });

  /// task, routine, block, sleep, windDown, work
  final String kind;
  final String id, title;
  final int start, end;
  final Task? task;
  final Routine? routine;
  final TimeBlock? block;
  final bool fixed;
  Map<String, Object?> toJson() => {'kind': kind, 'id': id, 'title': title, 'start': start, 'end': end, 'fixed': fixed};
}

class DayPlan {
  DayPlan({
    required this.day,
    required this.night,
    required this.slots,
    required this.untimed,
    required this.capacity,
    required this.planDay,
  });
  final String day;

  /// The night that ends on the morning after [day].
  final NightPlan night;
  final List<Slot> slots;
  final List<Task> untimed;
  final Capacity capacity;
  final PlanDay planDay;
  Map<String, Object?> toJson() => {
    'day': day,
    'window': {'start': planDay.window.start, 'end': planDay.window.end},
    'work': planDay.workHours == null ? null : {'start': planDay.workHours!.start, 'end': planDay.workHours!.end},
    'night': night.toJson(),
    'slots': [for (final s in slots) s.toJson()],
    'capacity': capacity.toJson(),
  };
}

class AchievementView {
  const AchievementView(this.def, this.unlockedDay, this.value);
  final AchievementDef def;
  final String? unlockedDay;
  final double value;
  double get progress => unlockedDay != null ? 1 : (value / def.threshold).clamp(0, 1).toDouble();

  /// Hidden ones keep their secret until they are reached, on the laptop as well.
  bool get secret => def.hidden && unlockedDay == null;
  Map<String, Object?> toJson() => {
    'key': def.key,
    'title': secret ? null : def.title.text,
    'detail': secret ? null : def.detail.text,
    'metric': secret ? null : def.metric.name,
    'threshold': secret ? null : def.threshold,
    'value': secret ? null : value,
    'progress': secret ? 0 : progress,
    'unlockedDay': unlockedDay,
  };
}

class StationView {
  const StationView({
    required this.xp,
    required this.coins,
    required this.altitude,
    required this.highest,
    required this.streak,
    required this.modules,
    required this.quests,
    required this.today,
  });
  final int xp, coins, altitude, highest;
  final StreakState streak;
  final List<StationModule> modules;
  final List<Quest> quests;
  final String today;
  int get level => Economy.levelOf(xp);
  RankPosition get rank => Economy.rankOf(xp, World.ranks.length);
  bool isDim(StationModule m) => m.lastActiveDay != null && Day.diff(m.lastActiveDay!, today) > Economy.moduleDimAfterDays;
  Map<String, Object?> toJson() => {
    'xp': xp,
    'level': level,
    'levelFrom': Economy.levelThreshold(level),
    'levelTo': Economy.levelThreshold(level + 1),
    'rank': World.ranks[rank.rank].text,
    'rankIndex': rank.rank,
    'division': rank.division,
    'rankProgress': rank.progress(xp),
    'coins': coins,
    'altitude': altitude,
    'highest': highest,
    'nextMilestone': Economy.nextMilestone(altitude),
    'streak': streak.toJson(),
    'modules': [
      for (final m in modules)
        {
          ...m.toJson(),
          'level': Economy.moduleLevel(m.points),
          'dim': isDim(m),
          'title': World.modules[m.key]!.text,
          'hint': World.moduleHints[m.key]!.text,
        },
    ],
    'quests': [for (final q in quests) q.toJson()],
  };
}

class GoalView {
  const GoalView(this.goal, this.pace, this.milestones);
  final Goal goal;
  final GoalPace pace;
  final List<Milestone> milestones;
}

/// Everything that is computed for reading. Used by the phone screens and by the server, so both always agree.
class Views {
  const Views(this.app);
  final AppCommands app;
  EntityStore get store => app.store;
  Settings get prefs => app.settings.current;
  LogicalClock get clock => app.clock;

  Future<SleepPlan> sleepPlan() async => await store.get<SleepPlan>(sleepPlanId) ?? const SleepPlan(id: sleepPlanId, freeDays: [6, 7]);

  // ---- planning -------------------------------------------------------------------------------

  Future<List<DayPlan>> days(String from, String to) async {
    final plan = await sleepPlan(), age = prefs.age, today = clock.today;
    final tasks = await store.list<Task>(where: 'scheduled_day BETWEEN ? AND ?', args: [from, to], order: 'scheduled_min, sort_order');
    final blocks = await store.list<TimeBlock>(where: 'day BETWEEN ? AND ?', args: [from, to], order: 'start_min');
    final routines = await store.list<Routine>(where: 'enabled = 1');
    final steps = <String, List<RoutineStep>>{};
    for (final s in await store.list<RoutineStep>(order: 'sort_order')) {
      (steps[s.routineId] ??= []).add(s);
    }
    final factors = prefs.map('estimateFactors');
    final areaOf = {for (final p in await store.list<Project>()) p.id: p.areaId};
    return [for (final day in Day.range(from, to)) _day(day, today, plan, age, tasks, blocks, routines, steps, factors, areaOf)];
  }

  static int minutesOf(Task t, Map<String, Object?> factors, Map<String, String?> areaOf) {
    final m = t.estimateMin ?? defaultEstimateMin;
    final f = factors[t.areaId ?? areaOf[t.projectId]];
    final left = m - t.actualMin;
    return f is num ? EstimateLearning(f.toDouble(), 5).apply(left > 5 ? left : 5) : (left > 5 ? left : 5);
  }

  DayPlan _day(
    String day,
    String today,
    SleepPlan plan,
    AgeBand age,
    List<Task> tasks,
    List<TimeBlock> blocks,
    List<Routine> routines,
    Map<String, List<RoutineStep>> steps,
    Map<String, Object?> factors,
    Map<String, String?> areaOf,
  ) {
    final morning = SleepEngine.nightFor(plan, day, age), night = SleepEngine.nightFor(plan, Day.add(day, 1), age);
    final bed = 1440 + night.bedOffset, windDown = 1440 + night.windDownOffset;
    final slots = <Slot>[];
    for (final r in routines) {
      if (!routineOn(r, day)) continue;
      final len = math.max(1, (RoutinePlayer.totalSec(steps[r.id] ?? const [], RunVersion.full) / 60).ceil());
      final start = switch (r.trigger) {
        RoutineTrigger.clock => r.triggerMin,
        RoutineTrigger.afterWake => morning.wakeMin + r.triggerMin,
        RoutineTrigger.beforeBed => bed - len - r.triggerMin,
        RoutineTrigger.manual => 0,
      };
      slots.add(Slot(kind: 'routine', id: r.id, title: r.title, start: start, end: start + len, routine: r, fixed: true));
    }
    for (final b in blocks.where((b) => b.day == day)) {
      slots.add(Slot(kind: 'block', id: b.id, title: b.title, start: b.startMin, end: b.endMin, block: b, fixed: b.locked));
    }
    final mine = tasks.where((t) => t.scheduledDay == day && t.status != TaskStatus.dropped).toList();
    for (final t in mine.where((t) => t.scheduledMin != null)) {
      slots.add(
        Slot(
          kind: 'task',
          id: t.id,
          title: t.title,
          start: t.scheduledMin!,
          end: t.scheduledMin! + (t.estimateMin ?? defaultEstimateMin),
          task: t,
          fixed: t.locked,
        ),
      );
    }
    slots.sort((a, b) => a.start != b.start ? a.start.compareTo(b.start) : a.id.compareTo(b.id));
    final open = mine.where((t) => t.status != TaskStatus.done).toList();
    final workday = prefs.ints('workDays').contains(Day.weekday(day)) && prefs.integer('workEnd') > prefs.integer('workStart');
    final planDay = PlanDay(
      day: day,
      window: Span(morning.wakeMin, math.max(morning.wakeMin, windDown)),
      busy: [
        for (final s in slots)
          if (s.kind != 'task' && s.block?.taskId == null) Span(s.start, s.end),
      ],
      workHours: workday ? Span(prefs.integer('workStart'), prefs.integer('workEnd')) : null,
    );
    return DayPlan(
      day: day,
      night: night,
      slots: slots,
      untimed: mine.where((t) => t.scheduledMin == null).toList(),
      planDay: planDay,
      capacity: Capacity.of(
        day: planDay,
        nowMin: day == today ? clock.logicalMinuteOf(clock.now()) : null,
        tasks: [
          for (final t in open)
            PlanTask(
              id: t.id,
              title: t.title,
              minutes: minutesOf(t, factors, areaOf),
              priority: t.priority,
              dueDay: t.dueDay,
              focusDay: t.focusDay,
            ),
        ],
      ),
    );
  }

  /// A preview only. Applying it is the separate `plan.apply` command.
  Future<PlanResult> autoPlan({required String from, required String to, List<String>? taskIds}) async {
    final today = clock.today, start = Day.max(from, today);
    if (to.compareTo(start) < 0) return const PlanResult([], {});
    final list = await days(start, to);
    final areas = {for (final a in await store.list<Area>()) a.id: a};
    final projects = {for (final p in await store.list<Project>()) p.id: p};
    final areaOf = {for (final p in projects.values) p.id: p.areaId};
    final rocks = {for (final g in await store.list<Goal>(where: "status = 'active'")) g.id};
    final factors = prefs.map('estimateFactors');
    final open = await store.list<Task>(where: "status IN ('todo','inbox')", order: 'sort_order, id');
    final chosen = open.where((t) {
      if (taskIds != null) return taskIds.contains(t.id) && !(t.locked && t.scheduledMin != null);
      if (t.scheduledMin != null && (t.locked || t.scheduledDay!.compareTo(start) >= 0)) return false;
      return t.scheduledDay == null ? t.status == TaskStatus.todo : t.scheduledDay!.compareTo(to) <= 0;
    }).toList();
    final ids = {for (final t in chosen) t.id};
    final fixed = <String, ({String day, int end})>{};
    final busy = <String, List<Span>>{};
    for (final t in open) {
      if (ids.contains(t.id) || t.scheduledDay == null || t.scheduledMin == null) continue;
      final end = t.scheduledMin! + (t.estimateMin ?? defaultEstimateMin);
      fixed[t.id] = (day: t.scheduledDay!, end: end);
      (busy[t.scheduledDay!] ??= []).add(Span(t.scheduledMin!, end));
    }
    final done = {
      for (final r in await store.rows("SELECT id FROM tasks WHERE status IN ('done','dropped') OR deleted_at IS NOT NULL"))
        r['id']! as String,
    };
    return AutoPlanner(peak: prefs.peak, bufferMin: prefs.integer('bufferMin')).plan(
      today: today,
      nowMin: clock.logicalMinuteOf(clock.now()),
      doneIds: done,
      fixed: fixed,
      days: [
        for (final d in list)
          PlanDay(day: d.day, window: d.planDay.window, busy: [...d.planDay.busy, ...?busy[d.day]], workHours: d.planDay.workHours),
      ],
      tasks: [
        for (final t in chosen)
          PlanTask(
            id: t.id,
            title: t.title,
            minutes: minutesOf(t, factors, areaOf),
            priority: t.priority,
            energy: t.energy,
            dueDay: t.dueDay,
            focusDay: t.focusDay,
            frogDay: t.frogDay,
            rock: rocks.contains(t.goalId ?? projects[t.projectId]?.goalId),
            // A day the user already chose is kept.
            notBefore: t.scheduledDay,
            blockedBy: t.blockedBy,
            order: t.sortOrder,
            where: switch (areas[t.areaId ?? areaOf[t.projectId]]) {
              null => PlanWhere.anywhere,
              final a => a.module == ModuleKey.workDeck ? PlanWhere.work : PlanWhere.personal,
            },
          ),
      ],
    );
  }

  /// Real duration compared with estimates, per area.
  Future<Map<String, EstimateLearning>> estimateFactors() async {
    final rows = await store.rows(
      "SELECT COALESCE(t.area_id, p.area_id) a, t.estimate_min e, t.actual_min m FROM tasks t LEFT JOIN projects p ON p.id = t.project_id WHERE t.status = 'done' AND t.deleted_at IS NULL AND t.estimate_min > 0 AND t.actual_min > 0 AND COALESCE(t.area_id, p.area_id) IS NOT NULL ORDER BY t.completed_at DESC LIMIT 500",
    );
    final by = <String, List<({int estimate, int actual})>>{};
    for (final r in rows) {
      final l = by[r['a']! as String] ??= [];
      if (l.length < 30) l.add((estimate: r['e']! as int, actual: r['m']! as int));
    }
    return {for (final e in by.entries) e.key: ?EstimateLearning.from(e.value)};
  }

  // ---- goals ----------------------------------------------------------------------------------

  Future<List<GoalView>> goals({String? where}) async {
    final ms = <String, List<Milestone>>{};
    for (final m in await store.list<Milestone>(order: 'sort_order, due_day')) {
      (ms[m.goalId] ??= []).add(m);
    }
    final counts = <String, (int, int)>{
      for (final r in await store.rows(
        "SELECT COALESCE(t.goal_id, p.goal_id) g, COUNT(*) n, SUM(t.status = 'done') d FROM tasks t LEFT JOIN projects p ON p.id = t.project_id WHERE t.deleted_at IS NULL AND t.status <> 'dropped' AND COALESCE(t.goal_id, p.goal_id) IS NOT NULL GROUP BY 1",
      ))
        r['g']! as String: (r['n']! as int, r['d']! as int),
    };
    return [
      for (final g in await store.list<Goal>(where: where ?? '1', order: 'sort_order, created_at'))
        GoalView(
          g,
          GoalPace.of(
            g,
            GoalPace.progressOf(
              g,
              milestones: ms[g.id]?.length ?? 0,
              milestonesDone: ms[g.id]?.where((m) => m.doneAt != null).length ?? 0,
              tasks: counts[g.id]?.$1 ?? 0,
              tasksDone: counts[g.id]?.$2 ?? 0,
            ),
            clock.today,
          ),
          ms[g.id] ?? const [],
        ),
    ];
  }

  // ---- game -----------------------------------------------------------------------------------

  Future<StationView> station() async {
    final r = (await store.rows(
      "SELECT COALESCE(SUM(CASE WHEN kind='xp' THEN amount END),0) x, COALESCE(SUM(CASE WHEN kind='coin' THEN amount END),0) c, COALESCE(SUM(CASE WHEN kind='altitude' THEN amount END),0) a FROM ledger",
    )).single;
    final today = clock.today;
    return StationView(
      xp: (r['x']! as num).toInt(),
      coins: (r['c']! as num).toInt(),
      altitude: Economy.startAltitude + (r['a']! as num).toInt(),
      highest: math.max(Economy.startAltitude, (await app.metrics.lifetime(Metric.altitude)).round()),
      streak: await streakState(store, today, prefs.text('firstDay')),
      modules: await store.list<StationModule>(order: 'slot'),
      quests: await store.list<Quest>(where: "end_day >= ? AND status <> 'expired'", args: [today], order: 'kind, id'),
      today: today,
    );
  }

  Future<List<AchievementView>> achievementList() async {
    final have = {for (final a in await store.list<Achievement>()) a.key: a.unlockedDay};
    final wanted = {for (final a in achievements) a.metric}.toList();
    final v = await app.metrics.values([for (final m in wanted) (m, '0000-01-01', '9999-12-31', null)]);
    return [for (final a in achievements) AchievementView(a, have[a.key], v[wanted.indexOf(a.metric)].toDouble())];
  }

  // ---- habits ---------------------------------------------------------------------------------

  Future<Map<String, Map<String, HabitLog>>> habitLogs({String? from}) async {
    final out = <String, Map<String, HabitLog>>{};
    for (final l in await store.list<HabitLog>(where: from == null ? '1' : 'logical_day >= ?', args: [?from])) {
      (out[l.habitId] ??= {})[l.logicalDay] = l;
    }
    return out;
  }

  // ---- insights -------------------------------------------------------------------------------

  static const measures = <String, Msg>{
    'tasks': Msg('Tasks done'),
    'priorities': Msg('Priorities done'),
    'focus': Msg('Focus minutes'),
    'habits': Msg('Habits kept'),
    'sleep': Msg('Sleep hours'),
    'energy': Msg('Morning energy'),
    'reading': Msg('Reading minutes'),
    'movement': Msg('Workout minutes'),
    'work': Msg('Work hours'),
    'social': Msg('Social media minutes (estimate)'),
    'reclaimed': Msg('Reclaimed minutes (estimate)'),
    'xp': Msg('XP'),
  };

  /// Value per day and measure. Counted activities are 0 on days the app was used without them;
  /// measured things (sleep, energy, social) are simply absent when unknown.
  Future<Map<String, Map<String, double>>> series(String from, String to, {bool health = true}) async {
    final first = prefs.text('firstDay') ?? clock.today;
    final start = Day.max(from, first), end = Day.min(to, clock.today);
    final zero = start.compareTo(end) > 0 ? <String, double>{} : {for (final d in Day.range(start, end)) d: 0.0};
    Future<Map<String, double>> q(String sql, {bool fill = true}) async => {
      if (fill) ...zero,
      for (final r in await store.rows(sql, [from, to])) r['d']! as String: (r['v']! as num).toDouble(),
    };
    final hs = health ? '' : "AND source <> 'health'";
    final social = await q(
      'SELECT d, SUM(u) v FROM (SELECT logical_day d, MAX(minutes) u FROM screen_samples WHERE accepted = 1 AND deleted_at IS NULL AND logical_day BETWEEN ? AND ? GROUP BY logical_day, group_id) GROUP BY d',
      fill: false,
    );
    final groups = await store.list<ScreenGroup>(where: 'baseline_min IS NOT NULL');
    final base = groups.fold<double>(0, (s, g) => s + g.baselineMin!);
    final since = groups.isEmpty ? null : Day.add(groups.map((g) => g.baselineStart).reduce(Day.max), 7);
    return {
      'tasks': await q(
        "SELECT completed_day d, COUNT(*) v FROM tasks WHERE status = 'done' AND deleted_at IS NULL AND completed_day BETWEEN ? AND ? GROUP BY 1",
      ),
      'priorities': await q(
        "SELECT completed_day d, COUNT(*) v FROM tasks WHERE status = 'done' AND focus_day <= completed_day AND deleted_at IS NULL AND completed_day BETWEEN ? AND ? GROUP BY 1",
      ),
      'focus': await q(
        "SELECT logical_day d, SUM(focused_min) v FROM focus_sessions WHERE status = 'done' AND deleted_at IS NULL AND logical_day BETWEEN ? AND ? GROUP BY 1",
      ),
      'habits': await q(
        "SELECT logical_day d, COUNT(*) v FROM habit_logs WHERE level IN ('normal','minimum') AND deleted_at IS NULL AND logical_day BETWEEN ? AND ? GROUP BY 1",
      ),
      'sleep': await q(
        'SELECT logical_day d, MAX(asleep_min) / 60.0 v FROM sleep_logs WHERE deleted_at IS NULL $hs AND logical_day BETWEEN ? AND ? GROUP BY 1',
        fill: false,
      ),
      'energy': await q(
        "SELECT logical_day d, energy v FROM check_ins WHERE kind = 'morning' AND energy IS NOT NULL AND deleted_at IS NULL AND logical_day BETWEEN ? AND ?",
        fill: false,
      ),
      'reading': await q(
        'SELECT logical_day d, SUM(minutes) v FROM reading_sessions WHERE deleted_at IS NULL AND logical_day BETWEEN ? AND ? GROUP BY 1',
      ),
      'movement': await q(
        'SELECT logical_day d, SUM(minutes) v FROM workouts WHERE deleted_at IS NULL $hs AND logical_day BETWEEN ? AND ? GROUP BY 1',
      ),
      'work': await q(
        'SELECT logical_day d, SUM(ended_at - started_at) / 3600000.0 v FROM work_sessions WHERE ended_at IS NOT NULL AND deleted_at IS NULL AND logical_day BETWEEN ? AND ? GROUP BY 1',
      ),
      'social': social,
      'reclaimed': {
        if (since != null)
          for (final e in social.entries)
            if (e.key.compareTo(since) >= 0 && e.key.compareTo(clock.today) < 0) e.key: math.max(0, base.round() - e.value).toDouble(),
      },
      'xp': await q("SELECT logical_day d, SUM(amount) v FROM ledger WHERE kind = 'xp' AND logical_day BETWEEN ? AND ? GROUP BY 1"),
    };
  }

  /// Minutes by area: focus and work sessions, reading and movement through their module's area.
  Future<Map<String, double>> timeByArea(String from, String to, {bool health = true}) async {
    final out = <String, double>{};
    void add(Object? area, Object? v) => out[area as String? ?? ''] = (out[area ?? ''] ?? 0) + (v! as num);
    for (final r in await store.rows(
      "SELECT COALESCE(t.area_id, tp.area_id, p.area_id) a, SUM(f.focused_min) v FROM focus_sessions f LEFT JOIN tasks t ON t.id = f.task_id LEFT JOIN projects tp ON tp.id = t.project_id LEFT JOIN projects p ON p.id = f.project_id WHERE f.status = 'done' AND f.book_id IS NULL AND f.deleted_at IS NULL AND f.logical_day BETWEEN ? AND ? GROUP BY 1",
      [from, to],
    )) {
      add(r['a'], r['v']);
    }
    for (final r in await store.rows(
      'SELECT p.area_id a, SUM(w.ended_at - w.started_at) / 60000.0 v FROM work_sessions w LEFT JOIN projects p ON p.id = w.project_id WHERE w.ended_at IS NOT NULL AND w.deleted_at IS NULL AND w.logical_day BETWEEN ? AND ? GROUP BY 1',
      [from, to],
    )) {
      add(r['a'], r['v']);
    }
    final byModule = {
      for (final a in await store.list<Area>())
        if (a.module != null) a.module!: a.id,
    };
    for (final (module, sql) in [
      (
        ModuleKey.library,
        'SELECT COALESCE(SUM(minutes), 0) v FROM reading_sessions WHERE deleted_at IS NULL AND logical_day BETWEEN ? AND ?',
      ),
      (
        ModuleKey.gymBay,
        "SELECT COALESCE(SUM(minutes), 0) v FROM workouts WHERE deleted_at IS NULL ${health ? '' : "AND source <> 'health'"} AND logical_day BETWEEN ? AND ?",
      ),
    ]) {
      final v = await store.scalar(sql, [from, to]);
      if (v > 0) add(byModule[module], v);
    }
    return out;
  }

  /// Planned against real minutes for finished tasks.
  Future<List<Map<String, Object?>>> plannedVsActual(String from, String to) => store.rows(
    "SELECT completed_day day, SUM(estimate_min) planned, SUM(actual_min) actual, COUNT(*) n FROM tasks WHERE status = 'done' AND estimate_min > 0 AND actual_min > 0 AND deleted_at IS NULL AND completed_day BETWEEN ? AND ? GROUP BY 1 ORDER BY 1",
    [from, to],
  );

  Future<SleepStats?> sleepStats({String? until, bool health = true}) async {
    final to = until ?? clock.today;
    final logs = await store.list<SleepLog>(
      where: "logical_day > ? AND logical_day <= ?${health ? '' : " AND source <> 'health'"}",
      args: [Day.add(to, -14), to],
      order: 'logical_day',
    );
    return SleepStats.of([
      for (final l in logs) SleepNight(l.logicalDay, clock.minuteOf(l.bedAt), clock.minuteOf(l.wakeAt), l.asleepMin, l.quality),
    ], safeTarget((await sleepPlan()).targetMin, prefs.age));
  }

  /// Facts about finished days only.
  Future<({List<Fact> facts, int days})> facts({bool health = true}) async {
    final to = Day.add(clock.today, -1), s = await series(Day.add(to, -179), to, health: health);
    final target = safeTarget((await sleepPlan()).targetMin, prefs.age);
    return (facts: factsFrom(s, sleepHours: math.min(target, minimumSleepMin(prefs.age)) / 60), days: s['tasks']!.length);
  }

  /// Everything the weekly review looks back on. [week] is a Monday.
  Future<WeekView> week(String week, {bool health = true}) => period(week, Day.add(week, 6), health: health);

  /// The same for any stretch of days, compared with the equally long one before.
  Future<WeekView> period(String week, String to, {bool health = true}) async {
    final days = Day.diff(week, to) + 1, before = Day.add(week, -days);
    final s = await series(before, to, health: health);
    Map<String, double> sums(String a, String b) => {
      for (final k in const ['tasks', 'priorities', 'focus', 'habits', 'reading', 'movement', 'work'])
        k: s[k]!.entries.where((e) => e.key.compareTo(a) >= 0 && e.key.compareTo(b) <= 0).fold(0, (x, e) => x + e.value),
    };
    final from = clock.at(week, clock.dayStartMin), until = clock.at(Day.add(to, 1), clock.dayStartMin);
    final wins = [
      for (final r in await store.rows(
        "SELECT title, 0 o, completed_at c FROM goals WHERE status = 'done' AND deleted_at IS NULL AND completed_at >= ?1 AND completed_at < ?2 "
        'UNION ALL SELECT title, 1, done_at FROM milestones WHERE deleted_at IS NULL AND done_at >= ?1 AND done_at < ?2 '
        "UNION ALL SELECT title, 2, completed_at FROM tasks WHERE status = 'done' AND deleted_at IS NULL AND focus_day IS NOT NULL AND completed_at >= ?1 AND completed_at < ?2 "
        'ORDER BY 2, 3 DESC LIMIT 8',
        [from, until],
      ))
        r['title']! as String,
    ];
    return WeekView(
      week: week,
      sums: sums(week, to),
      before: (prefs.text('firstDay') ?? clock.today).compareTo(before) <= 0 ? sums(before, Day.add(week, -1)) : null,
      sleepHours: _mean([
        for (final e in s['sleep']!.entries)
          if (e.key.compareTo(week) >= 0) e.value,
      ]),
      areas: await timeByArea(week, to, health: health),
      reclaimedMin: await reclaimedMinutes(week, to),
      wins: wins,
      review: (await store.list<Review>(where: 'week_start = ?', args: [week])).firstOrNull,
    );
  }

  /// When a rule would have run lately. Nothing is changed.
  Future<List<String>> ruleHistory(Rule r, {int days = 28}) async {
    final from = Day.add(clock.today, 1 - days), a = r.triggerArgs ?? const {};
    final (sql, arg) = switch (RuleTrigger.values.byName(r.trigger)) {
      RuleTrigger.routineDone => (
        "SELECT logical_day d FROM routine_runs WHERE status = 'done' AND logical_day >= ?1 AND (?2 IS NULL OR routine_id = ?2)",
        a['routineId'],
      ),
      RuleTrigger.habitKept => (
        "SELECT logical_day d FROM habit_logs WHERE level IN ('normal','minimum') AND logical_day >= ?1 AND (?2 IS NULL OR habit_id = ?2)",
        a['habitId'],
      ),
      RuleTrigger.taskDone => (
        "SELECT completed_day d FROM tasks WHERE status = 'done' AND completed_day >= ?1 AND (?2 IS NULL OR area_id = ?2)",
        a['areaId'],
      ),
      RuleTrigger.focusDone => (
        "SELECT logical_day d FROM focus_sessions WHERE status = 'done' AND logical_day >= ?1 AND ?2 IS NULL",
        null,
      ),
      RuleTrigger.launch => ("SELECT logical_day d FROM check_ins WHERE kind = 'morning' AND logical_day >= ?1 AND ?2 IS NULL", null),
      RuleTrigger.landing => ("SELECT logical_day d FROM check_ins WHERE kind = 'evening' AND logical_day >= ?1 AND ?2 IS NULL", null),
    };
    return [
      for (final x in await store.rows('$sql AND deleted_at IS NULL ORDER BY 1', [from, arg])) x['d']! as String,
    ];
  }

  static double? _mean(List<double> l) => l.isEmpty ? null : l.reduce((a, b) => a + b) / l.length;

  /// Best current streak of one habit etc. are pure functions of its logs, see [HabitEngine].
  Future<double> reclaimedMinutes(String from, String to) => app.metrics.value(Metric.reclaimedMin, from: from, to: to);
}

class WeekView {
  const WeekView({
    required this.week,
    required this.sums,
    required this.before,
    required this.sleepHours,
    required this.areas,
    required this.reclaimedMin,
    required this.wins,
    required this.review,
  });
  final String week;
  Map<String, Object?> toJson() => {
    'from': week,
    'sums': sums,
    'before': before,
    'sleepHours': sleepHours,
    'areas': areas,
    'reclaimedMin': reclaimedMin,
    'wins': wins,
  };
  final Map<String, double> sums, areas;

  /// The week before, null when the app was not used for all of it.
  final Map<String, double>? before;
  final double? sleepHours;
  final double reclaimedMin;

  /// Titles of reached goals, milestones and priorities.
  final List<String> wins;
  final Review? review;
}
