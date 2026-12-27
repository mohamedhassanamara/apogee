import 'dart:math' as math;

import '../entities/entities.dart';
import '../msg.dart';
import '../time/day.dart';

enum DueState { due, done, notDue }

abstract final class HabitEngine {
  static const gain = 0.065, minimumGain = 0.04, decay = 0.955;

  static LogLevel levelFor(Habit h, double value) => switch (h.type) {
    HabitType.yesNo || HabitType.avoid => value >= 1 ? LogLevel.normal : LogLevel.partial,
    _ => value >= h.target ? LogLevel.normal : (value >= h.minTarget && value > 0 ? LogLevel.minimum : LogLevel.partial),
  };

  static bool counts(LogLevel l) => l == LogLevel.normal || l == LogLevel.minimum;

  /// [weekDone] = other days of this week already completed.
  static bool isScheduled(Habit h, String day, {int weekDone = 0}) {
    if (h.archivedAt != null || day.compareTo(h.startDay) < 0) return false;
    return switch (h.schedule) {
      HabitSchedule.daily => true,
      HabitSchedule.days => h.days.contains(Day.weekday(day)),
      HabitSchedule.perWeek => weekDone < h.perWeek,
    };
  }

  static int weekDone(Map<String, LogLevel> logs, String day) {
    final start = Day.weekStart(day);
    var n = 0;
    for (var i = 0; i < 7; i++) {
      final d = Day.add(start, i);
      final l = logs[d];
      if (d != day && l != null && counts(l)) n++;
    }
    return n;
  }

  /// True when a day without completion really was a miss.
  /// For "X times a week" that is only when the remaining days can no longer reach X.
  static bool isMiss(Habit h, Map<String, LogLevel> logs, String day) {
    final l = logs[day];
    if (l != null && (counts(l) || l == LogLevel.skipped)) return false;
    if (h.schedule != HabitSchedule.perWeek) return isScheduled(h, day);
    if (day.compareTo(h.startDay) < 0) return false;
    final start = Day.weekStart(day);
    var before = 0;
    for (var d = start; d.compareTo(day) < 0; d = Day.add(d, 1)) {
      if (logs[d] != null && counts(logs[d]!)) before++;
    }
    final effectiveStart = Day.max(start, h.startDay);
    // A habit created on Friday is not expected to reach the full weekly number.
    final needed = math.min(h.perWeek, 7 - Day.diff(start, effectiveStart));
    return before + (6 - Day.diff(start, day)) < needed;
  }

  /// Rises with completions, falls gently with misses. One miss costs under 5%.
  static double strength(Habit h, Map<String, LogLevel> logs, String upTo) {
    var s = 0.0;
    for (var d = h.startDay; d.compareTo(upTo) <= 0; d = Day.add(d, 1)) {
      final l = logs[d];
      if (l == LogLevel.normal) {
        s += (100 - s) * gain;
      } else if (l == LogLevel.minimum) {
        s += (100 - s) * minimumGain;
      } else if (d != upTo && isMiss(h, logs, d)) {
        s *= decay;
      }
    }
    return s;
  }

  static int streak(Habit h, Map<String, LogLevel> logs, String today) {
    var n = 0;
    for (var d = today; d.compareTo(h.startDay) >= 0; d = Day.add(d, -1)) {
      final l = logs[d];
      if (l != null && counts(l)) {
        n++;
      } else if (d != today && isMiss(h, logs, d)) {
        break;
      }
    }
    return n;
  }

  /// Share of expected days that were completed in the [days] before [today]. Null when too little was expected.
  static double? successRate(Habit h, Map<String, LogLevel> logs, String today, int days) {
    if (Day.diff(h.startDay, today) < days) return null;
    var done = 0, missed = 0;
    for (var i = 1; i <= days; i++) {
      final d = Day.add(today, -i);
      final l = logs[d];
      if (l != null && counts(l)) {
        done++;
      } else if (isMiss(h, logs, d)) {
        missed++;
      }
    }
    return done + missed == 0 ? null : done / (done + missed);
  }

  static TargetSuggestion? suggest(Habit h, Map<String, LogLevel> logs, String today) {
    final low = successRate(h, logs, today, 14);
    if (low != null && low < 0.5) {
      final next = h.schedule == HabitSchedule.perWeek && h.perWeek > 1 ? null : _smaller(h);
      if (next != null) {
        return TargetSuggestion(
          next,
          null,
          Msg('{rate}% success over 14 days. A smaller target may fit better.', {'rate': (low * 100).round()}),
        );
      }
      if (h.schedule == HabitSchedule.perWeek && h.perWeek > 1) {
        return TargetSuggestion(
          null,
          h.perWeek - 1,
          Msg('{rate}% success over 14 days. One day less may fit better.', {'rate': (low * 100).round()}),
        );
      }
      return null;
    }
    final high = successRate(h, logs, today, 21);
    if (high != null && high > 0.9) {
      final next = _larger(h);
      if (next != null) {
        return TargetSuggestion(
          next,
          null,
          Msg('{rate}% success over 21 days. Ready for a small step up?', {'rate': (high * 100).round()}),
        );
      }
    }
    return null;
  }

  static double? _smaller(Habit h) {
    if (h.type != HabitType.count && h.type != HabitType.duration) return null;
    final v = math.max(h.minTarget, (h.target * 0.7).floorToDouble());
    return v < h.target && v > 0 ? v : null;
  }

  static double? _larger(Habit h) {
    if (h.type != HabitType.count && h.type != HabitType.duration) return null;
    return math.max(h.target + 1, (h.target * 1.15).roundToDouble());
  }

  static const startLimit = 3;

  /// Suggest another habit only when the existing ones are stable.
  static bool readyForMore(Iterable<Habit> active) => active.length < startLimit || active.every((h) => h.strength >= 55);
}

class TargetSuggestion {
  const TargetSuggestion(this.target, this.perWeek, this.reason);
  final double? target;
  final int? perWeek;
  final Msg reason;
  Map<String, Object?> toJson() => {'target': target, 'perWeek': perWeek, 'reason': reason.toJson()};
}
