import '../entities/entities.dart';
import '../msg.dart';
import '../time/day.dart';

enum PaceStatus { ahead, onPace, behind, noDeadline, reached }

class GoalPace {
  const GoalPace(this.status, this.progress, this.expected, this.explanation, this.perWeekNeeded);
  final PaceStatus status;

  /// 0..1
  final double progress, expected;
  final Msg explanation;
  final double? perWeekNeeded;
  Map<String, Object?> toJson() => {
    'status': status.name,
    'progress': progress,
    'expected': expected,
    'explanation': explanation.toJson(),
    'perWeekNeeded': perWeekNeeded,
  };

  /// Within this distance of the expected line counts as on pace.
  static const tolerance = 0.07;

  static double progressOf(Goal g, {int milestones = 0, int milestonesDone = 0, int tasks = 0, int tasksDone = 0}) {
    if (g.status == GoalStatus.done) return 1;
    final p = switch (g.mode) {
      GoalMode.manual => g.targetValue == g.startValue ? 0.0 : (g.currentValue - g.startValue) / (g.targetValue - g.startValue),
      GoalMode.milestones => milestones == 0 ? 0.0 : milestonesDone / milestones,
      GoalMode.tasks => tasks == 0 ? 0.0 : tasksDone / tasks,
    };
    return p.clamp(0.0, 1.0);
  }

  static GoalPace of(Goal g, double progress, String today) {
    if (progress >= 1) return GoalPace(PaceStatus.reached, 1, 1, const Msg('Target reached.'), null);
    if (g.deadline == null) {
      return GoalPace(PaceStatus.noDeadline, progress, progress, const Msg('No deadline, so there is no pace to compare with.'), null);
    }
    final total = Day.diff(g.startDay, g.deadline!);
    final passed = Day.diff(g.startDay, today);
    final expected = total <= 0 ? 1.0 : (passed / total).clamp(0.0, 1.0);
    final left = Day.diff(today, g.deadline!);
    final gap = progress - expected;
    final status = gap > tolerance
        ? PaceStatus.ahead
        : gap < -tolerance
        ? PaceStatus.behind
        : PaceStatus.onPace;
    return GoalPace(
      status,
      progress,
      expected,
      Msg('Day {day} of {total}: {expected}% of the time has passed and {progress}% is done.', {
        'day': passed.clamp(0, total < 0 ? 0 : total),
        'total': total < 0 ? 0 : total,
        'expected': (expected * 100).round(),
        'progress': (progress * 100).round(),
      }),
      left <= 0 ? null : (1 - progress) * (g.mode == GoalMode.manual ? (g.targetValue - g.startValue).abs() : 100) / (left / 7),
    );
  }
}
