import '../entities/entities.dart';
import '../time/day.dart';

/// What was planned for the goals of a season in one week, and how much of it was done.
class WeekScore {
  const WeekScore(this.planned, this.done);
  final int planned, done;

  /// Null when nothing was planned: an empty week is not a bad week.
  double? get share => planned == 0 ? null : done / planned;
  bool get strong => (share ?? 0) >= SeasonEngine.strongShare;
  Map<String, Object?> toJson() => {'planned': planned, 'done': done};
  static WeekScore? of(Object? j) => j is Map ? WeekScore((j['planned'] as num).toInt(), (j['done'] as num).toInt()) : null;
}

/// Twelve weeks for a few goals. Short enough to feel the end from the first day.
abstract final class SeasonEngine {
  static const weeks = 12, maxGoals = 3;

  /// Four fifths of the plan is an excellent week. Nobody needs a perfect one.
  static const strongShare = 0.8;

  /// Strong weeks needed for the beacon.
  static const strongNeeded = 6;

  static String weekStart(Season s, int n) => Day.add(s.startDay, (n - 1) * 7);
  static String weekEnd(Season s, int n) => Day.add(s.startDay, n * 7 - 1);
  static String endDay(Season s) => weekEnd(s, weeks);

  /// 1 to 12 while it runs, 0 before the start, 13 when the twelve weeks are over.
  static int weekOf(Season s, String day) {
    final d = Day.diff(s.startDay, day);
    return d < 0 ? 0 : (d ~/ 7 + 1).clamp(1, weeks + 1);
  }

  static bool isOver(Season s, String day) => weekOf(s, day) > weeks;
  static WeekScore? recorded(Season s, int n) => WeekScore.of(s.weeks?['$n']);
  static int strongWeeks(Season s) => [
    for (var n = 1; n <= weeks; n++)
      if (recorded(s, n)?.strong ?? false) n,
  ].length;
}
