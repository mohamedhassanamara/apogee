import 'dart:math' as math;

import '../time/day.dart';
import 'economy.dart';

/// Result of replaying the history of qualified days. Pure, so any correction to an old day gives the right streak.
class StreakState {
  const StreakState({
    this.current = 0,
    this.longest = 0,
    this.shields = 0,
    this.shieldProgress = 0,
    this.lost = 0,
    this.comebackDone = 0,
    this.brokenOn,
  });
  final int current, longest, shields, shieldProgress;

  /// Streak lost at the last break, while a comeback is still possible.
  final int lost;
  final int comebackDone;
  final String? brokenOn;
  bool get comebackActive => lost > 0;
  int get comebackReward => (lost / 2).ceil();
  Map<String, Object?> toJson() => {
    'current': current,
    'longest': longest,
    'shields': shields,
    'shieldProgress': shieldProgress,
    'comebackActive': comebackActive,
    'comebackDone': comebackDone,
    'comebackReward': comebackReward,
  };
}

enum StreakEventKind { increment, shieldEarned, shieldUsed, broken, restored }

class StreakEvent {
  const StreakEvent(this.kind, this.day, this.amount);
  final StreakEventKind kind;
  final String day;

  /// Change of the streak, or of the shield count for shield events.
  final int amount;
  String get sourceKey => '${kind.name}:$day';
}

class StreakResult {
  const StreakResult(this.state, this.events);
  final StreakState state;
  final List<StreakEvent> events;
}

abstract final class StreakEngine {
  /// [today] only counts when already qualified: an unfinished day is never a miss.
  static StreakResult replay({required Set<String> qualified, required String firstDay, required String today}) {
    final events = <StreakEvent>[];
    var current = 0, longest = 0, shields = 0, progress = 0, lost = 0, comeback = 0;
    String? brokenOn;
    final start = qualified.fold(firstDay, Day.min);
    for (var d = start; d.compareTo(today) <= 0; d = Day.add(d, 1)) {
      if (qualified.contains(d)) {
        current++;
        progress++;
        events.add(StreakEvent(StreakEventKind.increment, d, 1));
        if (lost > 0 && ++comeback >= Economy.comebackDays) {
          final back = (lost / 2).ceil();
          current += back;
          events.add(StreakEvent(StreakEventKind.restored, d, back));
          lost = 0;
          comeback = 0;
          brokenOn = null;
        }
        if (progress >= Economy.daysPerShield) {
          progress = 0;
          if (shields < Economy.maxShields) {
            shields++;
            events.add(StreakEvent(StreakEventKind.shieldEarned, d, 1));
          }
        }
        longest = math.max(longest, current);
        continue;
      }
      if (d == today) break;
      if (current > 0 && shields > 0) {
        shields--;
        events.add(StreakEvent(StreakEventKind.shieldUsed, d, -1));
        continue;
      }
      if (current > 0) {
        events.add(StreakEvent(StreakEventKind.broken, d, -current));
        // A failed comeback attempt does not replace the larger streak it tried to restore.
        if (current > lost) {
          lost = current;
          brokenOn = d;
        }
        current = 0;
        progress = 0;
      }
      comeback = 0;
      if (brokenOn != null && Day.diff(brokenOn, d) > Economy.comebackWindow) {
        lost = 0;
        brokenOn = null;
      }
    }
    return StreakResult(
      StreakState(
        current: current,
        longest: longest,
        shields: shields,
        shieldProgress: progress,
        lost: lost,
        comebackDone: comeback,
        brokenOn: brokenOn,
      ),
      events,
    );
  }

  static bool qualifies({required int priorities, required int habits}) => priorities >= 1 || habits >= Economy.habitsForDay;
}
