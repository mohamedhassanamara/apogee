import 'dart:math' as math;

import '../../domain/entities/entities.dart';
import '../../domain/goals/season.dart';
import '../../domain/habits/habits.dart';
import '../../domain/time/day.dart';
import '../store.dart';

/// Tasks and habits that belong to the goals of [s], counted for week [n].
/// Moving a task to another week is a decision, so it counts where it was planned last.
/// Tasks ticked seconds after they were written count for nothing, like everywhere else.
Future<WeekScore> weekScore(EntityStore store, Season s, int n) async {
  if (s.goalIds.isEmpty) return const WeekScore(0, 0);
  final from = SeasonEngine.weekStart(s, n), to = SeasonEngine.weekEnd(s, n);
  final marks = List.filled(s.goalIds.length, '?').join(',');
  final t = (await store.rows(
    '''SELECT COALESCE(SUM(t.status = 'done'), 0) d, COUNT(*) n FROM tasks t LEFT JOIN projects p ON p.id = t.project_id
WHERE t.deleted_at IS NULL AND COALESCE(t.goal_id, p.goal_id) IN ($marks) AND (
(t.status = 'done' AND t.completed_day BETWEEN ? AND ? AND (t.actual_min > 0 OR t.completed_at - t.created_at >= 120000))
OR (t.status = 'todo' AND t.scheduled_day BETWEEN ? AND ?))''',
    [...s.goalIds, from, to, from, to],
  )).single;
  var planned = (t['n']! as num).toInt(), done = (t['d']! as num).toInt();
  final habits = await store.list<Habit>(where: 'archived_at IS NULL AND goal_id IN ($marks)', args: s.goalIds);
  for (final h in habits) {
    final levels = {
      for (final l in await store.list<HabitLog>(where: 'habit_id = ? AND logical_day BETWEEN ? AND ?', args: [h.id, from, to]))
        l.logicalDay: l.level,
    };
    final kept = levels.values.where(HabitEngine.counts).length, skipped = levels.values.where((l) => l == LogLevel.skipped).length;
    final open = Day.range(from, to).where((d) => d.compareTo(h.startDay) >= 0).toList();
    final expected = h.schedule == HabitSchedule.perWeek
        ? math.min(h.perWeek, open.length)
        : math.max(0, open.where((d) => HabitEngine.isScheduled(h, d)).length - skipped);
    planned += expected;
    done += math.min(kept, expected);
  }
  return WeekScore(planned, done);
}

class SeasonView {
  const SeasonView(this.season, this.week, this.scores);
  final Season season;

  /// See [SeasonEngine.weekOf].
  final int week;

  /// One per week that has begun.
  final Map<int, WeekScore> scores;
  int get strong => scores.entries.where((e) => e.key < week && e.value.strong).length;
  Map<String, Object?> toJson() => {
    'season': season.toJson(),
    'week': week,
    'endDay': SeasonEngine.endDay(season),
    'strong': strong,
    'strongNeeded': SeasonEngine.strongNeeded,
    'scores': {
      for (final e in scores.entries) '${e.key}': {...e.value.toJson(), 'strong': e.value.strong},
    },
  };

  static Future<SeasonView?> active(EntityStore store, String today) async {
    final s = (await store.list<Season>(where: "status = 'active'", limit: 1)).firstOrNull;
    if (s == null) return null;
    final week = SeasonEngine.weekOf(s, today);
    return SeasonView(s, week, {
      for (var n = 1; n <= math.min(week, SeasonEngine.weeks); n++)
        n: (n < week ? SeasonEngine.recorded(s, n) : null) ?? await weekScore(store, s, n),
    });
  }
}

/// "I'm a reader": who somebody wants to be, and what they did for it.
class IdentityVotes {
  const IdentityVotes(this.name, this.week, this.total);
  final String name;
  final int week, total;
  Map<String, Object?> toJson() => {'name': name, 'week': week, 'total': total};

  /// Every kept habit, finished task and focus session that belongs to an identity is one vote.
  static Future<List<IdentityVotes>> all(EntityStore store, String today) async {
    final rows = await store.rows(
      '''
WITH who AS (
  SELECT id, 'h' k, trim(identity) n FROM habits WHERE deleted_at IS NULL AND trim(COALESCE(identity, '')) <> ''
  UNION ALL SELECT id, 'g', trim(identity) FROM goals WHERE deleted_at IS NULL AND trim(COALESCE(identity, '')) <> ''),
votes AS (
  SELECT w.id, l.logical_day d FROM who w JOIN habit_logs l ON w.k = 'h' AND l.habit_id = w.id AND l.deleted_at IS NULL AND l.level IN ('normal','minimum')
  UNION ALL SELECT w.id, t.completed_day FROM who w JOIN tasks t LEFT JOIN projects p ON p.id = t.project_id WHERE w.k = 'g' AND COALESCE(t.goal_id, p.goal_id) = w.id AND t.status = 'done' AND t.deleted_at IS NULL
  UNION ALL SELECT w.id, f.logical_day FROM who w JOIN focus_sessions f JOIN tasks t ON t.id = f.task_id LEFT JOIN projects p ON p.id = t.project_id WHERE w.k = 'g' AND COALESCE(t.goal_id, p.goal_id) = w.id AND f.status = 'done' AND f.focused_min >= 5 AND f.deleted_at IS NULL)
SELECT MIN(w.n) n, COUNT(v.d) total, COALESCE(SUM(v.d >= ?), 0) week FROM who w LEFT JOIN votes v ON v.id = w.id GROUP BY lower(w.n) ORDER BY week DESC, total DESC, 1''',
      [Day.weekStart(today)],
    );
    return [for (final r in rows) IdentityVotes(r['n']! as String, (r['week']! as num).toInt(), (r['total']! as num).toInt())];
  }
}
