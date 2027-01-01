import 'dart:math' as math;

import '../entities/entities.dart';
import '../msg.dart';
import 'economy.dart';

/// What the data layer can count between two days. Quests and achievements only use these.
enum Metric {
  priorities,
  tasks,
  oldTasks,
  habits,
  habitOne,
  routines,
  focusMin,
  deepMin,
  readingMin,
  pages,
  workouts,
  landings,
  launches,
  onBudgetDays, //
  sleepOnPlan,
  qualifiedDays,
  reclaimedMin,
  inboxCleared,
  milestones,
  reviews,
  minimums,
  booksFinished,
  bookNotes,
  goalsDone,
  focusDone,
  earlyRoutines,
  workShutdowns,
  bossesDefeated,
  questsDone,
  longestStreak,
  level,
  altitude,
  comebacks,
  shieldsUsed,
  lowPowerDays,
  fullModules,
  rewardsBought,
  perfectDays,
  tasksPlanned,
  frogs,
  steps,
  seasons,
  comebackDays,
}

class QuestContext {
  const QuestContext({
    this.prioritiesToday = 0,
    this.habitsDue = const [],
    this.focusAvgMin = 0,
    this.readingBook = false,
    this.pagesAvg = 0,
    this.oldTasks = 0,
    this.inbox = 0,
    this.routinesToday = 0,
    this.hasBudget = false,
    this.workoutPlanned = false,
    this.baselineDailyMin,
    this.lowEnergy = false,
    this.activeGoals = 0,
  });
  final int prioritiesToday, oldTasks, inbox, routinesToday, activeGoals;
  final List<Habit> habitsDue;
  final double focusAvgMin, pagesAvg;
  final bool readingBook, hasBudget, workoutPlanned, lowEnergy;
  final double? baselineDailyMin;
}

class QuestDraft {
  const QuestDraft(
    this.template,
    this.metric,
    this.target,
    this.title, {
    this.refId,
    this.xp = Economy.dailyQuestXp,
    this.kind = QuestKind.daily,
  });
  final String template;
  final Metric metric;
  final double target;
  final Msg title;
  final String? refId;
  final int xp;
  final QuestKind kind;
}

/// Builds quests from what the user already plans to do. Never asks for less sleep, more exercise than planned, or extra screen time.
abstract final class QuestMaker {
  static int _seed(String s) => s.codeUnits.fold(17, (h, c) => (h * 31 + c) & 0x3fffffff);

  static List<QuestDraft> daily(QuestContext c, String day, {Set<String> recent = const {}}) {
    final pool = <QuestDraft>[
      if (c.prioritiesToday > 0)
        QuestDraft(
          'priorities',
          Metric.priorities,
          math.min(c.prioritiesToday, c.lowEnergy ? 1 : 2).toDouble(),
          Msg('Finish {n, plural, one{# priority} other{# priorities}}', {'n': math.min(c.prioritiesToday, c.lowEnergy ? 1 : 2)}),
        ),
      if (c.habitsDue.length >= 2) QuestDraft('habits', Metric.habits, 2, const Msg('Keep 2 habits today')),
      for (final h in _weakest(c.habitsDue))
        QuestDraft('habitOne', Metric.habitOne, 1, Msg('Give "{habit}" a turn, minimum version counts', {'habit': h.title}), refId: h.id),
      if (!c.lowEnergy)
        QuestDraft(
          'focus',
          Metric.focusMin,
          _focusTarget(c.focusAvgMin),
          Msg('Focus for {n} minutes', {'n': _focusTarget(c.focusAvgMin).round()}),
        ),
      if (c.readingBook) QuestDraft('reading', Metric.readingMin, 15, const Msg('Read for 15 minutes')),
      if (c.oldTasks > 0) QuestDraft('oldTask', Metric.oldTasks, 1, const Msg('Finish or let go of one task older than two weeks')),
      if (c.inbox >= 3) QuestDraft('inbox', Metric.inboxCleared, 3, const Msg('Give 3 inbox items a place')),
      if (c.routinesToday > 0) QuestDraft('routine', Metric.routines, 1, const Msg('Run one of your routines')),
      if (c.hasBudget) QuestDraft('budget', Metric.onBudgetDays, 1, const Msg('Stay within your social budget')),
      if (c.workoutPlanned) QuestDraft('workout', Metric.workouts, 1, const Msg('Do the movement you planned')),
      QuestDraft('landing', Metric.landings, 1, const Msg('Close the day with the evening landing')),
      QuestDraft('launch', Metric.launches, 1, const Msg('Start the day with the morning launch')),
      QuestDraft('oneTask', Metric.tasks, 1, const Msg('Finish one task of any size')),
      QuestDraft('focusShort', Metric.focusMin, 15, const Msg('Protect 15 quiet minutes')),
    ];
    final seed = _seed(day);
    final ranked = [for (final (i, q) in pool.indexed) (q, _seed('$seed${q.template}$i') % 100 + (recent.contains(q.template) ? 200 : 0))]
      ..sort((a, b) => a.$2.compareTo(b.$2));
    final out = <QuestDraft>[];
    for (final (q, _) in ranked) {
      if (out.any((o) => o.metric == q.metric)) continue;
      out.add(q);
      if (out.length == 3) break;
    }
    return out;
  }

  static List<Habit> _weakest(List<Habit> due) =>
      due.isEmpty ? const [] : [(due.toList()..sort((a, b) => a.strength.compareTo(b.strength))).first];
  static double _focusTarget(double avg) => ((avg <= 0 ? 25 : avg * 1.1) / 5).round().clamp(5, 24) * 5.0;

  static QuestDraft weekly(QuestContext c, String weekStart) {
    final options = <QuestDraft>[
      QuestDraft(
        'weekFocus',
        Metric.focusMin,
        (_focusTarget(c.focusAvgMin) * 5),
        Msg('Focus for {n} minutes this week', {'n': (_focusTarget(c.focusAvgMin) * 5).round()}),
        xp: Economy.weeklyQuestXp,
        kind: QuestKind.weekly,
      ),
      const QuestDraft(
        'weekDays',
        Metric.qualifiedDays,
        5,
        Msg('Reach your daily minimum on 5 days'),
        xp: Economy.weeklyQuestXp,
        kind: QuestKind.weekly,
      ),
      if (c.activeGoals > 0)
        const QuestDraft(
          'weekPriorities',
          Metric.priorities,
          6,
          Msg('Finish 6 priorities this week'),
          xp: Economy.weeklyQuestXp,
          kind: QuestKind.weekly,
        ),
      if (c.readingBook)
        const QuestDraft(
          'weekReading',
          Metric.readingMin,
          90,
          Msg('Read for 90 minutes this week'),
          xp: Economy.weeklyQuestXp,
          kind: QuestKind.weekly,
        ),
    ];
    return options[_seed(weekStart) % options.length];
  }

  static const comeback = QuestDraft(
    'comeback',
    Metric.steps,
    1,
    Msg('One small thing today'),
    xp: Economy.comebackXp,
    kind: QuestKind.comeback,
  );

  /// The Drift has 15% of a baseline week as health. Without screen data The Backlog takes its place.
  static QuestDraft boss(QuestContext c) {
    final b = c.baselineDailyMin;
    if (b != null && b >= 20) {
      final health = math.max(30, b * 7 * 0.15).roundToDouble();
      return QuestDraft('drift', Metric.reclaimedMin, health, const Msg('The Drift'), xp: Economy.bossXp, kind: QuestKind.boss);
    }
    return QuestDraft(
      'backlog',
      Metric.oldTasks,
      c.oldTasks.clamp(3, 8).toDouble(),
      const Msg('The Backlog'),
      xp: Economy.bossXp,
      kind: QuestKind.boss,
    );
  }
}
