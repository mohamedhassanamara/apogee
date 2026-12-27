import '../entities/entities.dart';
import '../time/day.dart';
import 'sleep.dart';

/// One alarm the system should hold. Either weekly on [days] or once at [at].
class AlarmSpec {
  const AlarmSpec.weekly(this.id, this.minute, this.days) : at = null;
  const AlarmSpec.once(this.id, this.at, this.minute) : days = const [];

  /// Stable, so setting the same plan twice changes nothing.
  final String id;
  final int minute;
  final List<int> days;
  final int? at;
  Map<String, Object?> toJson() => {'id': id, 'minute': minute, 'days': days, 'at': at};
}

abstract final class AlarmPlan {
  static const daysAhead = 14;

  /// A stable week uses repeating alarms: they ring even when the app is not opened for months.
  /// While a shift plan moves the wake time, each of the next days gets its own alarm.
  static List<AlarmSpec> of(SleepPlan p, LogicalClock clock, AgeBand age) {
    if (!p.alarmOn) return const [];
    final today = clock.today, now = clock.now();
    if (SleepEngine.isShifting(p, today) || SleepEngine.isShifting(p, Day.add(today, 1))) {
      return [
        for (var i = 0; i < daysAhead; i++)
          if (SleepEngine.nightFor(p, Day.add(today, i), age) case final n when clock.at(n.day, n.wakeMin) > now)
            AlarmSpec.once('wake-${n.day}', clock.at(n.day, n.wakeMin), n.wakeMin),
      ];
    }
    final work = [
      for (var d = 1; d <= 7; d++)
        if (!p.freeDays.contains(d)) d,
    ];
    if (p.freeWakeMin == p.wakeMin || p.freeDays.isEmpty)
      return [
        AlarmSpec.weekly('wake-all', p.wakeMin, const [1, 2, 3, 4, 5, 6, 7]),
      ];
    return [if (work.isNotEmpty) AlarmSpec.weekly('wake-work', p.wakeMin, work), AlarmSpec.weekly('wake-free', p.freeWakeMin, p.freeDays)];
  }

  /// A small sum: enough to wake a mind, short enough not to annoy.
  static ({int a, int b, int answer}) puzzle(int seed) {
    final a = 6 + seed % 13, b = 7 + (seed ~/ 13) % 12;
    return (a: a, b: b, answer: a + b);
  }
}
