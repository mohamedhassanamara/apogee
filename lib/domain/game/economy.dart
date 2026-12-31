import 'dart:math' as math;

/// Every number of the game in one place.
abstract final class Economy {
  // XP
  static const priorityTask = 30;

  /// The frog pays a little more XP and clearly more coins, so ranks keep their pace and the shop feels it.
  static const frogTask = 35, frogCoins = 15;
  static const taskMin = 5, taskMax = 20;
  static const habitNormal = 15, habitMinimum = 6;
  static const routineFull = 25, routineShort = 12;
  static const focusPer5Min = 3;
  static const sleepOnPlan = 25;
  static const underBudget = 20;
  static const weeklyReview = 60;
  static const instantTask = 1;
  static const instantTaskMs = 2 * 60 * 1000;

  // Daily caps
  static const paidTasksPerDay = 10;
  static const paidFocusMinPerDay = 240;

  /// Low-power days protect the streak and pay part of the XP.
  static const lowPowerFactor = 0.6;
  static const lowPowerPerWeek = 2;
  static const boostFactor = 1.5;
  static const boostsPerWeek = 1;

  static int taskXp(int? estimateMin) => (taskMin + ((estimateMin ?? 20).clamp(5, 120) - 5) / 115 * (taskMax - taskMin)).round();
  static int focusXp(int paidMinutes) => paidMinutes ~/ 5 * focusPer5Min;
  static int coinsFor(int xp) => xp <= 1 ? 0 : math.max(1, xp ~/ 4);

  // Levels and ranks
  static const divisions = 3;

  /// XP needed to enter division [n], 0-based across all ranks.
  static int divisionThreshold(int n) => n <= 0 ? 0 : (112 * math.pow(n, 2.1) / 10).round() * 10;
  static int levelThreshold(int level) => 40 * level * (level - 1);
  static int levelOf(int xp) {
    var l = 1;
    while (levelThreshold(l + 1) <= xp) {
      l++;
    }
    return l;
  }

  static RankPosition rankOf(int xp, int ranks) {
    final max = ranks * divisions - 1;
    var n = 0;
    while (n < max && divisionThreshold(n + 1) <= xp) {
      n++;
    }
    final from = divisionThreshold(n), to = n == max ? null : divisionThreshold(n + 1);
    return RankPosition(n ~/ divisions, n % divisions + 1, from, to);
  }

  // Altitude
  static const startAltitude = 100;
  static const maxDailyLoss = 0.05;
  static const altitudeMilestones = [
    100,
    130,
    165,
    205,
    250,
    300,
    360,
    430,
    510,
    600,
    700,
    820,
    960,
    1120,
    1300,
    1500,
    1750,
    2050,
    2400,
    2800,
  ];
  static int milestoneFloor(int highest) => altitudeMilestones.lastWhere((m) => m <= highest, orElse: () => startAltitude);
  static int? nextMilestone(int altitude) => altitudeMilestones.where((m) => m > altitude).firstOrNull;

  /// Change for one closed day. [kept] / [commitments] is what the user planned for that day.
  static int altitudeDelta({
    required int current,
    required int highest,
    required bool qualified,
    required int kept,
    required int commitments,
    bool lowPower = false,
  }) {
    final ratio = commitments == 0 ? (qualified ? 1.0 : 0.0) : (kept / commitments).clamp(0.0, 1.0);
    if (qualified) {
      if (lowPower) return 2;
      // Climbing back to a height already reached is faster than reaching it the first time.
      final recovering = current < highest;
      return ((3 + 5 * ratio) * (recovering ? 2.2 : 1)).round();
    }
    final loss = (current * maxDailyLoss * (1 - ratio)).floor();
    return math.max(milestoneFloor(highest), current - loss) - current;
  }

  // Station modules
  static const moduleLevels = [0, 12, 45, 110, 220];
  static int moduleLevel(double points) => moduleLevels.lastIndexWhere((t) => points >= t) + 1;
  static const moduleDimAfterDays = 7;

  // Streaks
  static const habitsForDay = 2;
  static const daysPerShield = 7;
  static const maxShields = 2;
  static const comebackDays = 3;
  static const comebackWindow = 21;

  // Quests
  static const dailyQuestXp = 12, weeklyQuestXp = 60, bossXp = 120, comebackXp = 25;

  // Seasons
  static const strongWeekXp = 40, seasonXp = 150, seasonShortXp = 60;
}

class RankPosition {
  const RankPosition(this.rank, this.division, this.from, this.to);
  final int rank, division, from;
  final int? to;
  int get index => rank * Economy.divisions + division - 1;
  double progress(int xp) => to == null ? 1 : ((xp - from) / (to! - from)).clamp(0.0, 1.0);
}
