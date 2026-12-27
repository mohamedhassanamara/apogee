import '../entities/entities.dart';
import '../time/day.dart';

class ReadingStats {
  const ReadingStats({required this.minutes, required this.moved, this.perHour, this.minPerDay, this.finishDay});
  final int minutes;
  final double moved;

  /// Pages (or percent) per hour. Null below 20 timed minutes.
  final double? perHour, minPerDay;

  /// Null without a pace, or when it would take longer than two years.
  final String? finishDay;

  static const minimumMinutes = 20, windowDays = 14;

  static ReadingStats of(Book b, List<ReadingSession> sessions, String today) {
    final timed = sessions.where((s) => s.minutes > 0 && s.toPosition > s.fromPosition);
    final minutes = timed.fold<int>(0, (s, x) => s + x.minutes);
    final moved = timed.fold<double>(0, (s, x) => s + x.toPosition - x.fromPosition);
    final end = b.mode == BookMode.percent ? 100.0 : b.totalPages.toDouble();
    // Real pace of the last two weeks, counted from the first session inside them, quiet days included.
    final recent = sessions.where((s) => Day.diff(s.logicalDay, today) < windowDays && s.toPosition > s.fromPosition).toList();
    String? finish;
    double? perDay;
    if (recent.isNotEmpty && end > b.position) {
      final first = recent.map((s) => s.logicalDay).reduce(Day.min);
      final days = Day.diff(first, today) + 1;
      final pace = recent.fold<double>(0, (s, x) => s + x.toPosition - x.fromPosition) / (days < 3 ? 3 : days);
      perDay = recent.fold<int>(0, (s, x) => s + x.minutes) / days;
      final left = ((end - b.position) / pace).ceil();
      if (left <= 730) finish = Day.add(today, left);
    }
    return ReadingStats(
      minutes: minutes,
      moved: moved,
      perHour: minutes < minimumMinutes ? null : moved / (minutes / 60),
      minPerDay: perDay,
      finishDay: finish,
    );
  }

  /// Average pages per hour over page-based books, used to make reclaimed time concrete.
  static double? pagesPerHour(Iterable<Book> books, Iterable<ReadingSession> sessions) {
    final paged = {
      for (final b in books)
        if (b.mode == BookMode.pages) b.id,
    };
    var min = 0, pages = 0.0;
    for (final s in sessions) {
      if (!paged.contains(s.bookId) || s.minutes <= 0 || s.toPosition <= s.fromPosition) continue;
      min += s.minutes;
      pages += s.toPosition - s.fromPosition;
    }
    return min < 60 ? null : pages / (min / 60);
  }
}
