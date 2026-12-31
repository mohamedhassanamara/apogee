import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../tools/tool_menu.dart';
import '../../domain/content/tools.dart';
import '../../domain/entities/entities.dart';
import '../../domain/habits/habits.dart';

Map<String, LogLevel> levelsOf(Map<String, Map<String, HabitLog>>? logs, String id) => {
  for (final e in (logs?[id] ?? const <String, HabitLog>{}).entries) e.key: e.value.level,
};

String amount(Habit h, double v) => h.unit.isEmpty ? plain(v) : '${plain(v)} ${h.unit}';

String scheduleText(Habit h) => switch (h.schedule) {
  HabitSchedule.daily => tr('Every day'),
  HabitSchedule.days => h.days.map(weekdayName).join(', '),
  HabitSchedule.perWeek => tr('{n, plural, one{# time a week} other{# times a week}}', {'n': h.perWeek}),
};

String minimumText(Habit h) => h.minLabel.isNotEmpty
    ? h.minLabel
    : (h.type == HabitType.yesNo || h.type == HabitType.avoid ? tr('a small version') : amount(h, h.minTarget));

/// The Habits tool.
class HabitsPage extends ConsumerWidget {
  const HabitsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider).value;
    if (habits == null) return AppPage(title: tr('Habits'), children: const []);
    final due = ref.watch(dueHabitsProvider);
    final rest = habits.where((h) => !due.any((d) => d.id == h.id)).toList();
    return AppPage(
      title: tr('Habits'),
      actions: [ToolMenu(ToolKey.habits)],
      bottomPadding: Space.xxxl,
      children: [
        if (habits.isEmpty)
          Anchor(
            'habits.add',
            child: EmptyState(
              icon: LucideIcons.sprout,
              title: tr('Start with one habit'),
              body: tr('Small and tied to something you already do. Up to three is a good beginning.'),
              action: tr('Choose a habit'),
              onAction: () => context.push('/habit-new'),
            ),
          )
        else ...[
          if (due.isNotEmpty) Anchor('habits.today', child: HabitGroup(due)),
          if (rest.isNotEmpty) ...[SectionHeader(tr('Not due today')), HabitGroup(rest)],
          const SizedBox(height: Space.md),
          if (HabitEngine.readyForMore(habits))
            Anchor(
              'habits.add',
              child: AppButton(tr('Add a habit'), icon: LucideIcons.plus, kind: ButtonKind.tonal, onTap: () => context.push('/habit-new')),
            )
          else ...[
            Notice(tr('Your habits are still settling in. Adding the next one is easier once they feel automatic.')),
            const SizedBox(height: Space.sm),
            Anchor(
              'habits.add',
              child: AppButton(tr('Add one anyway'), kind: ButtonKind.ghost, onTap: () => context.push('/habit-new')),
            ),
          ],
        ],
      ],
    );
  }
}

/// The Routines tool.
class RoutinesPage extends ConsumerWidget {
  const RoutinesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(routinesProvider).value ?? const <Routine>[];
    return AppPage(
      title: tr('Routines'),
      actions: [ToolMenu(ToolKey.routines)],
      bottomPadding: Space.xxxl,
      children: [
        if (routines.isEmpty)
          Anchor(
            'routines.add',
            child: EmptyState(
              icon: LucideIcons.listOrdered,
              title: tr('Which part of the day gets lost?'),
              body: tr('A routine plays your steps one after another, so you do not have to think. Six templates are ready.'),
              action: tr('Choose a routine'),
              onAction: () => context.push('/routine-new'),
            ),
          )
        else ...[
          Anchor('routines.list', child: RoutineList(routines)),
          const SizedBox(height: Space.md),
          Anchor(
            'routines.add',
            child: AppButton(tr('New routine'), icon: LucideIcons.plus, kind: ButtonKind.tonal, onTap: () => context.push('/routine-new')),
          ),
        ],
      ],
    );
  }
}

class RoutineList extends ConsumerWidget {
  const RoutineList(this.routines, {super.key});
  final List<Routine> routines;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final steps = ref.watch(stepsProvider).value ?? const {};
    final done = {for (final r in ref.watch(todayRunsProvider).value ?? const <RoutineRun>[]) r.routineId};
    return RowGroup(
      children: [
        for (final r in routines)
          ListRow(
            icon: routineIcon(r.kind),
            iconColor: context.c.calmText,
            title: r.title,
            detail: [
              tr('{n, plural, one{# step} other{# steps}}', {'n': steps[r.id]?.length ?? 0}),
              triggerText(r),
              if (done.contains(r.id)) tr('done today'),
            ].join('  ·  '),
            chevron: true,
            onTap: () => context.push('/routine/${r.id}'),
          ),
      ],
    );
  }
}

IconData routineIcon(RoutineKind k) => switch (k) {
  RoutineKind.morning => LucideIcons.sunrise,
  RoutineKind.evening => LucideIcons.moon,
  RoutineKind.workStart => LucideIcons.briefcase,
  RoutineKind.workShutdown => LucideIcons.doorClosed,
  RoutineKind.custom => LucideIcons.listChecks,
};

String triggerText(Routine r) => switch (r.trigger) {
  RoutineTrigger.clock => tr('at {time}', {'time': _clock(r.triggerMin)}),
  RoutineTrigger.afterWake => r.triggerMin == 0 ? tr('after waking') : tr('{n} min after waking', {'n': r.triggerMin}),
  RoutineTrigger.beforeBed => tr('before bed'),
  RoutineTrigger.manual => tr('when you start it'),
};
String _clock(int m) => '${(m ~/ 60 % 24).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

class HabitGroup extends StatelessWidget {
  const HabitGroup(this.habits, {super.key});
  final List<Habit> habits;
  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
    child: AnimatedItems<Habit>(
      items: habits,
      idOf: (h) => h.id,
      builder: (_, h, _) => HabitRow(h, key: ValueKey(h.id)),
    ),
  );
}

/// One tap completes, a long press offers the minimum version and skipping.
class HabitRow extends ConsumerWidget {
  const HabitRow(this.h, {super.key});
  final Habit h;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider), all = ref.watch(habitLogsProvider).value;
    final log = all?[h.id]?[today], levels = levelsOf(all, h.id);
    final level = log?.level, done = level != null && HabitEngine.counts(level);
    final low = ref.watch(summaryProvider).value?.lowPower ?? false;
    final color = areaColor(context, h.color), measured = h.type == HabitType.count || h.type == HabitType.duration;
    final goal = low ? h.minTarget : h.target;
    final value = log?.value ?? 0;
    final streak = HabitEngine.streak(h, levels, today);
    final detail = [
      if (level == LogLevel.skipped)
        tr('Skipped today')
      else if (low && !done)
        tr('Today: {min}', {'min': minimumText(h)})
      else if (measured)
        tr('{a} of {b}', {'a': plain(value), 'b': amount(h, goal)})
      else if (h.cue.isNotEmpty)
        h.cue,
      if (level == LogLevel.minimum) tr('small version done'),
      if (streak > 1) tr('{n} in a row', {'n': streak}),
    ].join('  ·  ');
    Future<void> tap() async {
      if (done) {
        await ref.act('habit.clear', {'id': h.id}, true);
      } else if (low) {
        await ref.act('habit.log', {'id': h.id, 'minimum': true});
      } else {
        await ref.act('habit.log', {'id': h.id});
      }
    }

    return Pressable(
      scale: 0.985,
      semanticLabel: '${h.title}, $detail',
      onTap: () => context.push('/habit/${h.id}'),
      onLongPress: () => habitMenu(context, ref, h),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(Space.sm, Space.sm, Space.xs, Space.sm),
        child: Row(
          children: [
            ProgressRing(
              value: done ? 1 : (measured ? (value / goal).clamp(0, 1).toDouble() : 0),
              size: 44,
              stroke: 3.5,
              color: color,
              child: Icon(iconOf(h.icon), size: 19, color: color),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(h.title, style: context.t.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (detail.isNotEmpty) Text(detail, style: context.t.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
            if (measured && !done && !low)
              AppIconButton(
                LucideIcons.plus,
                label: tr('Add to {title}', {'title': h.title}),
                onTap: () => ref.act('habit.log', {'id': h.id, 'delta': step(h)}, value + step(h) < h.minTarget),
              ),
            CheckCircle(
              done: done,
              color: color,
              label: done ? tr('Undo {title}', {'title': h.title}) : tr('Complete {title}', {'title': h.title}),
              onTap: tap,
            ),
          ],
        ),
      ),
    );
  }

  static double step(Habit h) => h.target <= 12 ? 1 : (h.target <= 60 ? 5 : 10);
}

Future<void> habitMenu(BuildContext context, WidgetRef ref, Habit h) {
  final app = ref.app;
  final amountText = TextEditingController();
  return showAppSheet<void>(
    context,
    title: h.title,
    builder: (sheet) {
      void go(String c, [Map<String, Object?> a = const {}]) {
        Navigator.pop(sheet);
        act(app, c, {'id': h.id, ...a});
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (h.type == HabitType.count || h.type == HabitType.duration) ...[
            AppField(controller: amountText, decimal: true, label: tr('Amount today'), suffix: h.unit, onSubmitted: (_) {}),
            const SizedBox(height: Space.sm),
            AppButton(
              tr('Save amount'),
              onTap: () {
                final v = double.tryParse(amountText.text.replaceAll(',', '.'));
                if (v == null || v < 0) return toastError(tr('Please enter a number'));
                go('habit.log', {'value': v});
              },
            ),
            const SizedBox(height: Space.md),
          ],
          RowGroup(
            children: [
              ListRow(icon: LucideIcons.check, title: tr('Done'), onTap: () => go('habit.log')),
              ListRow(
                icon: LucideIcons.feather,
                title: tr('Small version'),
                detail: minimumText(h),
                onTap: () => go('habit.log', {'minimum': true}),
              ),
              ListRow(
                icon: LucideIcons.skipForward,
                title: tr('Skip today'),
                detail: tr('Neutral: strength and streak stay as they are'),
                onTap: () => go('habit.skip'),
              ),
              ListRow(icon: LucideIcons.eraser, title: tr('Clear today'), onTap: () => go('habit.clear')),
            ],
          ),
        ],
      );
    },
  );
}
