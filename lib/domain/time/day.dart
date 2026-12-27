import 'package:timezone/timezone.dart' as tz;

/// Calendar arithmetic on `YYYY-MM-DD` strings. Always done in UTC so no clock change can shift a day.
abstract final class Day {
  static DateTime parse(String d) =>
      DateTime.utc(int.parse(d.substring(0, 4)), int.parse(d.substring(5, 7)), int.parse(d.substring(8, 10)));

  static bool isValid(String d) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(d)) return false;
    return of(parse(d)) == d;
  }

  static String of(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static String ymd(int y, int m, int d) => of(DateTime.utc(y, m, d));
  static String add(String day, int n) {
    final d = parse(day);
    return of(DateTime.utc(d.year, d.month, d.day + n));
  }

  /// Days from [a] to [b].
  static int diff(String a, String b) => parse(b).difference(parse(a)).inDays;

  /// Monday = 1.
  static int weekday(String day) => parse(day).weekday;
  static String weekStart(String day) => add(day, 1 - weekday(day));
  static int daysInMonth(int y, int m) => DateTime.utc(y, m + 1, 0).day;
  static String max(String a, String b) => a.compareTo(b) >= 0 ? a : b;
  static String min(String a, String b) => a.compareTo(b) <= 0 ? a : b;
  static List<String> range(String from, String to) => [for (var i = 0; i <= diff(from, to); i++) add(from, i)];
}

/// Turns instants into logical days and back, in the user's current zone.
class LogicalClock {
  const LogicalClock(this.location, {this.dayStartMin = 240, this.now = _systemNow});
  final tz.Location location;

  /// The logical day starts this many minutes after midnight (default 04:00).
  final int dayStartMin;
  final int Function() now;

  static int _systemNow() => DateTime.now().millisecondsSinceEpoch;

  tz.TZDateTime local(int ms) => tz.TZDateTime.fromMillisecondsSinceEpoch(location, ms);

  String dayOf(int ms) {
    final l = local(ms);
    final d = Day.ymd(l.year, l.month, l.day);
    // Compare wall clock, not elapsed time, so a 23 or 25 hour day still starts at the chosen hour.
    return l.hour * 60 + l.minute < dayStartMin ? Day.add(d, -1) : d;
  }

  String get today => dayOf(now());

  /// Minutes from midnight on the wall clock.
  int minuteOf(int ms) {
    final l = local(ms);
    return l.hour * 60 + l.minute;
  }

  int get nowMin => minuteOf(now());

  /// Position inside the logical day: 01:00 belongs to the evening before, so it returns 1500 (25 * 60).
  int logicalMinuteOf(int ms) {
    final m = minuteOf(ms);
    return m < dayStartMin ? m + 1440 : m;
  }

  /// Instant of a wall clock time on a calendar day. [min] may exceed 1440 for times after midnight.
  /// A time skipped by daylight saving resolves to the moment right after the gap.
  int at(String day, int min) {
    final d = Day.parse(day);
    return tz.TZDateTime(location, d.year, d.month, d.day, min ~/ 60, min % 60).millisecondsSinceEpoch;
  }

  int startOf(String day) => at(day, dayStartMin);
  int endOf(String day) => startOf(Day.add(day, 1));
}

/// 0..1439 shown as wall clock.
String hhmm(int min) => '${(min ~/ 60 % 24).toString().padLeft(2, '0')}:${(min % 60).toString().padLeft(2, '0')}';

String durationText(num minutes) {
  final m = minutes.round();
  if (m < 60) return '${m}m';
  return m % 60 == 0 ? '${m ~/ 60}h' : '${m ~/ 60}h ${m % 60}m';
}
