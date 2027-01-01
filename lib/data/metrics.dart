import '../domain/entities/entities.dart';
import '../domain/game/economy.dart';
import '../domain/game/quests.dart';
import 'store.dart';

const _done = "(level = 'normal' OR level = 'minimum')";

/// Counts real activity between two logical days, both included. Quests, achievements, station and insights all read from here.
class Metrics {
  const Metrics(this.store);
  final EntityStore store;

  /// SQL that yields one number. `:a` and `:b` are the day limits, `:r` an optional reference.
  static String sqlFor(Metric m) {
    String span(String c) => '$c BETWEEN :a AND :b';
    String count(String table, String where) => 'SELECT COUNT(*) FROM $table WHERE deleted_at IS NULL AND $where';
    String sum(String table, String col, String where) => 'SELECT COALESCE(SUM($col), 0) FROM $table WHERE deleted_at IS NULL AND $where';
    return switch (m) {
      Metric.priorities => count(
        'tasks',
        "status = 'done' AND ${span('completed_day')} AND focus_day IS NOT NULL AND focus_day <= completed_day",
      ),
      Metric.frogs => count('tasks', "status = 'done' AND ${span('completed_day')} AND frog_day IS NOT NULL AND frog_day <= completed_day"),
      Metric.steps =>
        "SELECT (SELECT COUNT(*) FROM tasks WHERE deleted_at IS NULL AND status = 'done' AND ${span('completed_day')}) + (SELECT COUNT(*) FROM habit_logs WHERE deleted_at IS NULL AND $_done AND ${span('logical_day')}) + (SELECT COUNT(*) FROM focus_sessions WHERE deleted_at IS NULL AND status = 'done' AND focused_min >= 5 AND ${span('logical_day')})",
      Metric.seasons => count('seasons', "status = 'done' AND :a <= :b"),
      Metric.comebackDays => count('quests', "kind = 'comeback' AND status = 'done' AND ${span('period_day')}"),
      Metric.tasks => count('tasks', "status = 'done' AND ${span('completed_day')}"),
      Metric.oldTasks => count(
        'tasks',
        "status IN ('done','dropped') AND ${span('completed_day')} AND created_at < completed_at - 1209600000",
      ),
      Metric.tasksPlanned => count('tasks', span('scheduled_day')),
      Metric.habits => count('habit_logs', '$_done AND ${span('logical_day')}'),
      Metric.habitOne => count('habit_logs', '$_done AND ${span('logical_day')} AND habit_id = :r'),
      Metric.minimums => count('habit_logs', "level = 'minimum' AND ${span('logical_day')}"),
      Metric.routines => count('routine_runs', "status = 'done' AND done_steps <> '[]' AND ${span('logical_day')}"),
      Metric.earlyRoutines =>
        "SELECT COUNT(*) FROM routine_runs r JOIN routines k ON k.id = r.routine_id WHERE r.deleted_at IS NULL AND r.status = 'done' AND r.done_steps <> '[]' AND k.kind = 'morning' AND ${span('r.logical_day')} AND EXISTS (SELECT 1 FROM ledger l WHERE l.base_key = 'early:' || r.id)",
      Metric.focusMin => sum('focus_sessions', 'focused_min', "status = 'done' AND ${span('logical_day')}"),
      Metric.deepMin => sum('focus_sessions', 'focused_min', "status = 'done' AND deep = 1 AND ${span('logical_day')}"),
      Metric.focusDone => count('focus_sessions', "status = 'done' AND outcome = 'done' AND ${span('logical_day')}"),
      Metric.readingMin => sum('reading_sessions', 'minutes', span('logical_day')),
      Metric.pages =>
        "SELECT COALESCE(SUM(CASE WHEN b.mode = 'pages' THEN MAX(0, s.to_position - s.from_position) ELSE MAX(0, s.to_position - s.from_position) * b.total_pages / 100.0 END), 0) FROM reading_sessions s JOIN books b ON b.id = s.book_id WHERE s.deleted_at IS NULL AND ${span('s.logical_day')}",
      Metric.workouts => count('workouts', span('logical_day')),
      Metric.landings => count('check_ins', "kind = 'evening' AND ${span('logical_day')}"),
      Metric.launches => count('check_ins', "kind = 'morning' AND ${span('logical_day')}"),
      Metric.onBudgetDays => _paid('budget', span('logical_day')),
      Metric.sleepOnPlan => _paid('sleep', span('logical_day')),
      Metric.reclaimedMin =>
        "SELECT COALESCE(SUM(MAX(0, ROUND(base) - used)), 0) FROM (SELECT (SELECT SUM(baseline_min) FROM screen_groups WHERE deleted_at IS NULL AND baseline_min IS NOT NULL) base, SUM(u) used FROM (SELECT s.logical_day d, MAX(s.minutes) u FROM screen_samples s JOIN screen_groups g ON g.id = s.group_id AND g.baseline_min IS NOT NULL AND g.deleted_at IS NULL WHERE s.deleted_at IS NULL AND s.accepted = 1 AND ${span('s.logical_day')} AND s.logical_day > date(g.baseline_start, '+6 days') GROUP BY s.logical_day, s.group_id) GROUP BY d)",
      Metric.qualifiedDays => count('day_summaries', 'qualified = 1 AND ${span('logical_day')}'),
      Metric.perfectDays => count('day_summaries', 'closed = 1 AND commitments >= 5 AND kept = commitments AND ${span('logical_day')}'),
      Metric.lowPowerDays => count('day_summaries', 'low_power = 1 AND ${span('logical_day')}'),
      Metric.shieldsUsed => _paidKind('shieldUsed', span('logical_day')),
      Metric.comebacks => _paidKind('restored', span('logical_day')),
      Metric.inboxCleared => "SELECT COUNT(DISTINCT ref_id) FROM ledger WHERE base_key LIKE 'inbox:%' AND ${span('logical_day')}",
      Metric.milestones => count(
        'milestones',
        "done_at IS NOT NULL AND EXISTS (SELECT 1 FROM ledger l WHERE l.base_key = 'milestone:' || milestones.id AND ${span('l.logical_day')})",
      ),
      Metric.goalsDone => count(
        'goals',
        "status = 'done' AND EXISTS (SELECT 1 FROM ledger l WHERE l.base_key = 'goal:' || goals.id AND ${span('l.logical_day')})",
      ),
      Metric.reviews => count('reviews', 'completed_at IS NOT NULL AND ${span('week_start')}'),
      Metric.booksFinished => count('books', "status = 'finished' AND ${span('finished_day')}"),
      Metric.bookNotes => count('book_notes', ':a <= :b'),
      Metric.workShutdowns =>
        "SELECT COUNT(*) FROM routine_runs r JOIN routines k ON k.id = r.routine_id WHERE r.status = 'done' AND k.kind = 'workShutdown' AND r.deleted_at IS NULL AND ${span('r.logical_day')}",
      Metric.bossesDefeated => count('quests', "kind = 'boss' AND status = 'done' AND ${span('period_day')}"),
      Metric.questsDone => count('quests', "status = 'done' AND ${span('period_day')}"),
      Metric.longestStreak => "SELECT COALESCE(MAX(streak_after), 0) FROM day_summaries WHERE ${span('logical_day')}",
      Metric.altitude =>
        "SELECT COALESCE(MAX(t), 0) FROM (SELECT SUM(amount) OVER (ORDER BY rowid) + ${Economy.startAltitude} t FROM ledger WHERE kind = 'altitude' AND ${span('logical_day')})",
      Metric.level => "SELECT COALESCE(SUM(amount), 0) FROM ledger WHERE kind = 'xp' AND ${span('logical_day')}",
      Metric.fullModules => count('station_modules', 'points >= ${Economy.moduleLevels.last} AND :a <= :b'),
      Metric.rewardsBought => "SELECT COALESCE(SUM(times_bought), 0) FROM shop_items WHERE kind = 'reward' AND :a <= :b",
    };
  }

  static String _paid(String prefix, String span) =>
      "SELECT COUNT(*) FROM (SELECT base_key FROM ledger WHERE kind = 'xp' AND base_key LIKE '$prefix:%' AND $span GROUP BY base_key HAVING SUM(amount) > 0)";
  static String _paidKind(String prefix, String span) =>
      "SELECT COUNT(*) FROM (SELECT base_key FROM ledger WHERE base_key LIKE '$prefix:%' AND $span GROUP BY base_key HAVING SUM(amount) <> 0)";

  static const _from = '0000-01-01', _to = '9999-12-31';

  Future<double> value(Metric m, {String from = _from, String to = _to, String? refId}) async =>
      (await values([(m, from, to, refId)])).single;

  /// Reads many metrics in one round trip.
  Future<List<double>> values(List<(Metric, String, String, String?)> wanted) async {
    if (wanted.isEmpty) return const [];
    final args = <Object?>[];
    final cols = <String>[];
    for (final (i, (m, a, b, r)) in wanted.indexed) {
      final sql = sqlFor(m).replaceAllMapped(RegExp(':([abr])'), (x) {
        args.add(switch (x[1]) {
          'a' => a,
          'b' => b,
          _ => r ?? '',
        });
        return '?${args.length}';
      });
      cols.add('($sql) AS v$i');
    }
    final row = (await store.rows('SELECT ${cols.join(', ')}', args)).single;
    return [
      for (final (i, w) in wanted.indexed)
        w.$1 == Metric.level ? Economy.levelOf(((row['v$i'] as num?) ?? 0).toInt()).toDouble() : ((row['v$i'] as num?) ?? 0).toDouble(),
    ];
  }

  Future<double> lifetime(Metric m) => value(m);

  static Metric byName(String n) => Metric.values.byName(n);
  static bool isDone(HabitLog l) => l.level == LogLevel.normal || l.level == LogLevel.minimum;
}
