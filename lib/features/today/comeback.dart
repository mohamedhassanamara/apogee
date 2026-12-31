import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/habits/habits.dart';
import '../focus/start.dart';
import '../habits/habits_view.dart' show dueHabitsProvider, minimumText;

/// Never miss twice. One small thing on the day after a missed one, and nothing about the day before.
class ComebackCard extends ConsumerWidget {
  const ComebackCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(stationProvider).value?.quests.where((q) => q.kind == QuestKind.comeback).firstOrNull;
    final today = ref.watch(todayProvider), logs = ref.watch(habitLogsProvider).value, due = ref.watch(dueHabitsProvider);
    final habit = due.where((h) {
      final l = logs?[h.id]?[today]?.level;
      return l == null || !HabitEngine.counts(l) && l != LogLevel.skipped;
    }).firstOrNull;
    final task =
        ref.watch(prioritiesProvider).value?.where((t) => t.status == TaskStatus.todo).firstOrNull ?? ref.watch(nowItemProvider)?.task;
    return Reveal(
      visible: q?.status == QuestStatus.active,
      child: Padding(
        padding: const EdgeInsets.only(top: Space.md),
        child: Anchor(
          'today.comeback',
          child: AppCard(
            color: context.c.calmSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.rocket, size: 20, color: context.c.calmText),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Text(tr('Comeback mission'), style: context.t.label.copyWith(color: context.c.calmText)),
                    ),
                    if (q != null) Text(tr('+{n} XP', {'n': q.xp}), style: context.t.label.copyWith(color: context.c.calmText)),
                  ],
                ),
                const SizedBox(height: Space.sm),
                Text(tr('One small thing today'), style: context.t.section),
                const SizedBox(height: Space.xs),
                Text(
                  tr('One quiet day changes nothing. Any finished task, kept habit or five minutes of focus counts.'),
                  style: context.t.secondary,
                ),
                const SizedBox(height: Space.md),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.sm,
                  children: [
                    if (habit != null)
                      AppChip(
                        '${habit.title}: ${minimumText(habit)}',
                        icon: LucideIcons.feather,
                        onTap: () => ref.act('habit.log', {'id': habit.id, 'minimum': true}),
                      ),
                    if (task != null)
                      AppChip(
                        tr('5 minutes of "{title}"', {'title': task.title}),
                        icon: LucideIcons.play,
                        onTap: () => startFocusOn(context, ref, task: task, min: smallStart),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
