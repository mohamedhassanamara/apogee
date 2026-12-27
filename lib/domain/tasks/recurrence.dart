import '../time/day.dart';

enum RecurrenceKind { daily, weekdays, monthly, everyN, afterDone }

/// When a repeating task comes back. Stored as JSON on the task.
class Recurrence {
  const Recurrence(this.kind, {this.days = const [], this.interval = 1, this.monthDay = 1});
  final RecurrenceKind kind;
  final List<int> days;
  final int interval;
  final int monthDay;

  static Recurrence? fromJson(Map<String, Object?>? j) {
    if (j == null) return null;
    final kind = RecurrenceKind.values.where((k) => k.name == j['kind']).firstOrNull;
    if (kind == null) return null;
    final days = ((j['days'] as List?) ?? const []).whereType<num>().map((e) => e.toInt()).where((d) => d >= 1 && d <= 7).toSet().toList()
      ..sort();
    if (kind == RecurrenceKind.weekdays && days.isEmpty) return null;
    return Recurrence(
      kind,
      days: days,
      interval: ((j['interval'] as num?)?.toInt() ?? 1).clamp(1, 365),
      monthDay: ((j['monthDay'] as num?)?.toInt() ?? 1).clamp(1, 31),
    );
  }

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    if (kind == RecurrenceKind.weekdays) 'days': days,
    if (kind == RecurrenceKind.everyN || kind == RecurrenceKind.afterDone) 'interval': interval,
    if (kind == RecurrenceKind.monthly) 'monthDay': monthDay,
  };

  bool matches(String day, String anchor) => switch (kind) {
    RecurrenceKind.daily => true,
    RecurrenceKind.weekdays => days.contains(Day.weekday(day)),
    RecurrenceKind.monthly => _monthly(Day.parse(day).year, Day.parse(day).month) == day,
    RecurrenceKind.everyN => Day.diff(anchor, day) >= 0 && Day.diff(anchor, day) % interval == 0,
    RecurrenceKind.afterDone => false,
  };

  /// The 31st falls back to the last day of shorter months.
  String _monthly(int y, int m) {
    final first = DateTime.utc(y, m);
    final last = Day.daysInMonth(first.year, first.month);
    return Day.ymd(first.year, first.month, monthDay > last ? last : monthDay);
  }

  /// Next occurrence after completing the one planned on [planned] on [doneOn].
  /// Late completions never create a pile of missed copies: the next date is always after [doneOn].
  String next({required String planned, required String doneOn}) {
    if (kind == RecurrenceKind.afterDone) return Day.add(doneOn, interval);
    final from = Day.max(planned, doneOn);
    if (kind == RecurrenceKind.monthly) {
      final d = Day.parse(from);
      final same = _monthly(d.year, d.month);
      return same.compareTo(from) > 0 ? same : _monthly(d.year, d.month + 1);
    }
    if (kind == RecurrenceKind.everyN) {
      final steps = Day.diff(planned, from) ~/ interval + 1;
      return Day.add(planned, steps * interval);
    }
    var d = Day.add(from, 1);
    while (!matches(d, planned)) {
      d = Day.add(d, 1);
    }
    return d;
  }

  @override
  bool operator ==(Object other) => other is Recurrence && other.toJson().toString() == toJson().toString();
  @override
  int get hashCode => toJson().toString().hashCode;
}
