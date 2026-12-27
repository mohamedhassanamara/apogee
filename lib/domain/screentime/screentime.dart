import 'dart:math' as math;

class UsageSample {
  const UsageSample(this.minutes, this.at);
  final int minutes, at;
}

/// One event as the monitor wrote it. [fresh] marks events right after monitoring was set up again:
/// iOS then reports every threshold already passed at once.
class RawSample {
  const RawSample(this.groupId, this.minutes, this.at, {this.fresh = false});
  final String groupId;
  final int minutes, at;
  final bool fresh;
  static RawSample? parse(Object? j) {
    if (j is! Map) return null;
    final (g, m, a) = (j['groupId'], j['minutes'], j['at']);
    return g is String && m is int && a is int ? RawSample(g, m, a, fresh: j['fresh'] == true) : null;
  }
}

abstract final class ScreenTimeEngine {
  static const maxGroups = 4, baselineDays = 7, passesPerDay = 3, passMinutes = [5, 10, 15];

  /// Usage thresholds in minutes. Fine at first, wider later, to stay well inside the system's event budget.
  static final List<int> ladder = [
    for (var m = 5; m <= 60; m += 5) m,
    for (var m = 70; m <= 120; m += 10) m,
    for (var m = 135; m <= 180; m += 15) m,
    for (var m = 210; m <= 360; m += 30) m,
  ];

  /// Threshold events misfire, repeat and arrive out of order. A sample is kept only when it is physically possible:
  /// usage cannot exceed the time since the day began, nor grow faster than the clock between two samples.
  static bool isPlausible(UsageSample s, {required int dayStart, required List<UsageSample> accepted}) {
    const slackMin = 2;
    final sinceStart = (s.at - dayStart) / 60000;
    if (s.minutes <= 0 || sinceStart < 0 || s.minutes > sinceStart + slackMin || s.minutes > 1440) return false;
    for (final o in accepted) {
      if (o.minutes == s.minutes) return false;
      final dt = (s.at - o.at) / 60000, dm = s.minutes - o.minutes;
      if (dt >= 0 && dm > dt + slackMin) return false;
      if (dt < 0 && -dm > -dt + slackMin) return false;
      // A later event with a lower threshold is only a late delivery when it comes shortly after.
      if (dt > 5 && dm < 0) return false;
    }
    return true;
  }

  /// Of the burst after a new registration only the highest threshold says something.
  static List<RawSample> collapse(Iterable<RawSample> raw) {
    final out = <RawSample>[], burst = <String, RawSample>{};
    void close(String g) {
      final b = burst.remove(g);
      if (b != null) out.add(b);
    }

    for (final s in raw.toList()..sort((a, b) => a.at.compareTo(b.at))) {
      final b = burst[s.groupId];
      if (s.fresh && (b == null || s.at - b.at < 120000)) {
        if (b == null || s.minutes > b.minutes) burst[s.groupId] = s;
      } else {
        close(s.groupId);
        out.add(s);
      }
    }
    burst.keys.toList().forEach(close);
    return out;
  }

  /// The next step to propose, or null when it is too early or the goal is reached.
  static int? proposal({required double? baseline, required int? limit, required int goal, required int? daysSinceStep}) {
    if (baseline == null) return null;
    if (limit == null) return nextLimit(baseline, goal).clamp(5, 600);
    if (limit <= goal || daysSinceStep == null || daysSinceStep < 7) return null;
    return nextLimit(limit.toDouble(), goal).clamp(5, 600);
  }

  static int estimate(Iterable<UsageSample> accepted) => accepted.fold(0, (m, s) => math.max(m, s.minutes));

  /// Average of the observation week. Null until a week has passed and at least 5 of its days have data.
  static double? baseline(Iterable<int> minutesPerObservedDay, {required int daysElapsed}) {
    final v = minutesPerObservedDay.take(baselineDays).toList();
    return daysElapsed < baselineDays || v.length < 5 ? null : v.reduce((a, b) => a + b) / v.length;
  }

  /// Next daily limit: about 12% less per week, never below the user's own goal.
  static int nextLimit(double current, int goal) =>
      math.max(goal, math.min((current * 0.88 / 5).round() * 5, math.max(goal, current.floor() - 1)));

  static List<int> reductionPlan(double baseline, int goal) {
    final out = <int>[];
    var v = baseline;
    while (out.length < 30) {
      final n = nextLimit(v, goal);
      out.add(n);
      if (n <= goal) break;
      v = n.toDouble();
    }
    return out;
  }

  static int reclaimed(double? baseline, int used) => baseline == null ? 0 : math.max(0, baseline.round() - used);
}
