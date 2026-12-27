import 'dart:math' as math;

import '../entities/entities.dart';
import '../msg.dart';
import '../time/day.dart';

enum AgeBand { teen, adult }

/// Sleep limits the app never goes below, whatever the user or an import asks for.
int minimumSleepMin(AgeBand age) => age == AgeBand.teen ? 480 : 420;
int safeTarget(int target, AgeBand age) => target.clamp(minimumSleepMin(age), 660);

/// Signed distance on the clock face, -720..720.
int clockDelta(int from, int to) => (to - from + 720) % 1440 - 720;

class NightPlan {
  const NightPlan({required this.day, required this.wakeMin, required this.bedMin, required this.windDownMin, required this.targetMin});

  /// The day the user wakes up on.
  final String day;

  /// Clock minutes, 0..1439.
  final int wakeMin, bedMin, windDownMin;
  final int targetMin;
  Map<String, Object?> toJson() => {
    'day': day,
    'wakeMin': wakeMin,
    'bedMin': bedMin,
    'windDownMin': windDownMin,
    'targetMin': targetMin,
    'bedOffset': bedOffset,
    'windDownOffset': windDownOffset,
  };

  /// Offset of the bedtime from midnight of [day]: negative means the evening before.
  int get bedOffset => wakeMin - targetMin;
  int get windDownOffset => bedOffset - ((bedMin - windDownMin) % 1440);
}

abstract final class SleepEngine {
  static const shiftStepMin = 15, shiftEveryDays = 2;

  static int wakeMinOn(SleepPlan p, String day) {
    if (p.freeDays.contains(Day.weekday(day))) {
      // During a shift the free days move along, otherwise weekends would undo the week.
      return isShifting(p, day) ? shiftedWake(p, day) : p.freeWakeMin;
    }
    return isShifting(p, day) ? shiftedWake(p, day) : p.wakeMin;
  }

  static NightPlan nightFor(SleepPlan p, String day, AgeBand age) {
    final wake = wakeMinOn(p, day), target = safeTarget(p.targetMin, age);
    final bed = (wake - target) % 1440;
    return NightPlan(day: day, wakeMin: wake, bedMin: bed, windDownMin: (bed - p.windDownMin) % 1440, targetMin: target);
  }

  static bool isShifting(SleepPlan p, String day) =>
      p.shiftFromMin != null &&
      p.shiftToMin != null &&
      p.shiftStartDay != null &&
      day.compareTo(p.shiftStartDay!) >= 0 &&
      shiftedWake(p, day) != p.shiftToMin;

  static int shiftedWake(SleepPlan p, String day) {
    final total = clockDelta(p.shiftFromMin!, p.shiftToMin!);
    final active = math.max(0, Day.diff(p.shiftStartDay!, day) - p.shiftHeldDays);
    final moved = math.min(total.abs(), (active ~/ shiftEveryDays + 1) * shiftStepMin);
    return (p.shiftFromMin! + moved * total.sign) % 1440;
  }

  static int shiftDays(int from, int to) => (clockDelta(from, to).abs() / shiftStepMin).ceil() * shiftEveryDays;

  /// Two missed nights in a row hold the current step for two more days.
  static bool shouldHold(List<bool> lastNightsOnPlan) =>
      lastNightsOnPlan.length >= 2 && !lastNightsOnPlan.last && !lastNightsOnPlan[lastNightsOnPlan.length - 2];

  static Msg? freeDayWarning(SleepPlan p) {
    final d = clockDelta(p.wakeMin, p.freeWakeMin).abs();
    return d > 60
        ? Msg('Free days differ from workdays by {time}. A gap above 1 hour makes Monday mornings harder.', {'time': durationText(d)})
        : null;
  }

  static const tolerance = 30;

  /// Paid only for a night near the plan that is long enough. Never for less than the healthy minimum.
  static bool onPlan({required NightPlan plan, required int bedMin, required int wakeMin, required int asleepMin, required AgeBand age}) =>
      clockDelta(plan.bedMin, bedMin).abs() <= tolerance &&
      clockDelta(plan.wakeMin, wakeMin).abs() <= tolerance &&
      asleepMin >= minimumSleepMin(age) &&
      asleepMin >= plan.targetMin - 10;
}

class SleepNight {
  const SleepNight(this.day, this.bedMin, this.wakeMin, this.asleepMin, [this.quality]);
  final String day;
  final int bedMin, wakeMin, asleepMin;
  final int? quality;
}

class SleepStats {
  const SleepStats({required this.nights, required this.averageMin, required this.consistency, required this.shortfallMin});
  final int nights;
  final int averageMin;

  /// 0..100. 100 = same mid-sleep time every night, 0 = two hours of average drift or more. Null below 5 nights.
  final int? consistency;
  final int shortfallMin;
  Map<String, Object?> toJson() => {'nights': nights, 'averageMin': averageMin, 'consistency': consistency, 'shortfallMin': shortfallMin};

  /// [nights] should cover the last 14 days.
  static SleepStats? of(List<SleepNight> nights, int targetMin) {
    if (nights.isEmpty) return null;
    final avg = nights.fold<int>(0, (s, n) => s + n.asleepMin) / nights.length;
    int? cons;
    if (nights.length >= 5) {
      final mids = [for (final n in nights) (n.bedMin + (n.wakeMin - n.bedMin) % 1440 / 2) % 1440];
      // Circular mean, so 23:50 and 00:10 are neighbours.
      final x = mids.fold<double>(0, (s, m) => s + math.cos(m / 1440 * 2 * math.pi)),
          y = mids.fold<double>(0, (s, m) => s + math.sin(m / 1440 * 2 * math.pi));
      final mean = math.atan2(y, x) / (2 * math.pi) * 1440;
      final dev = mids.fold<double>(0, (s, m) => s + ((m - mean + 720) % 1440 - 720).abs()) / mids.length;
      cons = (100 * (1 - dev / 120)).clamp(0, 100).round();
    }
    return SleepStats(
      nights: nights.length,
      averageMin: avg.round(),
      consistency: cons,
      shortfallMin: nights.fold<int>(0, (s, n) => s + math.max(0, targetMin - n.asleepMin)),
    );
  }

  /// A gentle, one-time hint after at least 10 poor ratings in 14 nights.
  static bool persistentlyPoor(List<SleepNight> nights) => nights.where((n) => (n.quality ?? 5) <= 2).length >= 10;
}
