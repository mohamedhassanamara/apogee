import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/commands/task_commands.dart' show maxPriorities;
import '../../data/read/now.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../game/juno.dart';
import '../focus/start.dart';
import '../habits/habits_view.dart';
import '../learn/training_card.dart';
import '../routines/routine_pages.dart';
import '../settings/notifications_page.dart';
import '../tasks/capture.dart';
import '../tasks/day_view.dart';
import '../tasks/plan_tab.dart';
import '../season/season_page.dart';
import '../tasks/task_row.dart';
import 'comeback.dart';
import 'heavy_week.dart';
import 'ready.dart';

String greeting(int minute) => minute < 720 ? tr('Good morning') : (minute < 1080 ? tr('Good afternoon') : tr('Good evening'));

class TodayTab extends ConsumerWidget {
  const TodayTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider), plan = ref.watch(dayPlanProvider(today)).value;
    final due = ref.watch(dueHabitsProvider);
    final low = ref.watch(summaryProvider).value?.lowPower ?? false;
    final station = ref.watch(stationProvider).value;
    final groups = ref.watch(screenProvider).value ?? const <GroupUse>[];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 120),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dayLong(today), style: context.t.secondary),
                      Semantics(header: true, child: Text(greeting(ref.watch(minuteProvider)), style: context.t.title)),
                    ],
                  ),
                ),
                if (station != null)
                  AppChip(
                    '${station.streak.current}',
                    icon: LucideIcons.flame,
                    selected: station.streak.current > 0,
                    semanticLabel: tr('{n, plural, =0{No streak yet} one{# day streak} other{# day streak}}', {
                      'n': station.streak.current,
                    }),
                    onTap: () => context.go('/station'),
                  ),
                AppIconButton(
                  LucideIcons.graduationCap,
                  color: context.c.textMuted,
                  label: tr('Learn'),
                  onTap: () => context.push('/learn'),
                ),
                AppIconButton(
                  low ? LucideIcons.batteryLow : LucideIcons.batteryMedium,
                  color: low ? context.c.warningText : context.c.textMuted,
                  label: low ? tr('Low-power day is on') : tr('Low-power day'),
                  onTap: () => _lowPower(context, ref, low),
                ),
              ],
            ),
            const SizedBox(height: Space.lg),
            const Anchor('today.card', child: NowCard()),
            const ComebackCard(),
            const SeasonCard(onlyWhenOver: true),
            const JunoCard(),
            const HeavyWeekCard(),
            const TrainingCard(),
            if (low)
              Padding(
                padding: const EdgeInsets.only(top: Space.md),
                child: Notice(tr('Low-power day: minimum versions count in full for your streak.'), icon: LucideIcons.batteryLow),
              ),
            const IgnoredReminder(),
            const Anchor('today.priorities', child: Priorities()),
            const AlsoToday(),
            if (plan != null) ...[
              SectionHeader(
                tr('Coming up'),
                action: tr('Whole day'),
                onAction: () {
                  ref.read(planSectionProvider.notifier).go(PlanSection.day);
                  context.go('/plan');
                },
              ),
              Anchor('today.coming', child: Timeline(plan, showNow: true, compact: true)),
              if (plan.capacity.overMin > 0) ...[const SizedBox(height: Space.md), CapacityCard(plan)],
            ],
            if (due.isNotEmpty) ...[
              SectionHeader(
                tr('Habits'),
                action: tr('All'),
                onAction: () {
                  ref.read(planSectionProvider.notifier).go(PlanSection.habits);
                  context.go('/plan');
                },
              ),
              Anchor('today.habits', child: HabitGroup(due)),
            ],
            const InboxPeek(),
            if (groups.isNotEmpty) ...[
              SectionHeader(tr('Social media today'), action: tr('Details'), onAction: () => context.push('/screentime')),
              BudgetCard(groups),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _lowPower(BuildContext context, WidgetRef ref, bool on) async {
    if (on) {
      await ref.act('day.lowPower', {'on': false});
      return;
    }
    final app = ref.app;
    if (await confirm(
      context,
      title: tr('Make today a low-power day?'),
      body: tr(
        'Every habit switches to its minimum version. Your streak stays safe and XP is a little lower. You can use this twice a week.',
      ),
      action: tr('Low-power day'),
    )) {
      await act(app, 'day.lowPower', {'on': true});
    }
  }
}

/// Answers one question: what now?
class NowCard extends ConsumerWidget {
  const NowCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(nowItemProvider);
    if (n == null) return const Skeleton(height: 190);
    final minute = ref.watch(minuteProvider), app = ref.app, s = n.slot, t = n.task;
    final routine = n.run == null ? null : ref.watch(routinesProvider).value?.where((r) => r.id == n.run!.routineId).firstOrNull;
    final focusTask = n.focus?.taskId == null ? null : ref.watch(taskProvider(n.focus!.taskId!)).value;
    Widget button(String l, IconData i, VoidCallback f, {bool tonal = false}) =>
        AppButton(l, icon: i, onTap: f, kind: tonal ? ButtonKind.tonal : ButtonKind.primary);
    Widget focusOn(Task t) => Anchor(
      'today.start',
      child: button(
        tr('Start, {time}', {'time': durationText(focusLength(ref, t))}),
        LucideIcons.play,
        () => startFocusOn(context, ref, task: t),
      ),
    );
    Widget done(Task t) => button(tr('Done'), LucideIcons.check, () => act(app, 'task.complete', {'id': t.id}), tonal: true);
    final (String label, String title, String detail, List<Widget> actions) = switch (n.kind) {
      NowKind.focus => (
        tr('In focus'),
        focusTask?.title ?? (n.focus!.intention.isEmpty ? tr('Focus session') : n.focus!.intention),
        n.focus!.pausedAt != null ? tr('Paused') : tr('Running'),
        [button(tr('Open timer'), LucideIcons.timer, () => context.go('/focus'))],
      ),
      NowKind.run => (
        tr('In progress'),
        routine?.title ?? tr('Routine'),
        tr('Step {n}', {'n': n.run!.stepIndex + 1}),
        [button(tr('Continue'), LucideIcons.play, () => context.push('/player'))],
      ),
      NowKind.launch => (
        tr('Morning launch'),
        tr('Set the course for today'),
        tr('Sleep, energy, three priorities. About a minute.'),
        [button(tr('Begin'), LucideIcons.sunrise, () => context.push('/launch'))],
      ),
      NowKind.landing => (
        tr('Evening landing'),
        tr('Bring the day in'),
        tr('See what got done, clear the rest, choose tomorrow\'s start.'),
        [button(tr('Begin'), LucideIcons.moon, () => context.push('/landing'))],
      ),
      NowKind.routine => (
        tr('Now'),
        s!.title,
        '${span(s.start, s.end)}  ·  ${durationText(s.end - s.start)}',
        [
          button(
            n.late ? tr('See what still fits') : tr('Start routine'),
            LucideIcons.play,
            () => n.late ? context.push('/routine/${s.id}') : startRoutine(context, ref, s.id, RunVersion.full),
          ),
        ],
      ),
      NowKind.task => (tr('Now'), t!.title, tr('until {time}', {'time': hhmm(s!.end)}), [focusOn(t), done(t)]),
      NowKind.block => (
        tr('Now'),
        s!.title,
        tr('until {time}', {'time': hhmm(s.end)}),
        [button(tr('See the day'), LucideIcons.calendar, () => _day(context, ref), tonal: true)],
      ),
      NowKind.suggestion => (
        tr('Suggested next'),
        t!.title,
        [
          if (t.estimateMin != null) tr('about {time}', {'time': durationText(t.estimateMin!)}),
          if (s != null) tr('{title} at {time}', {'title': s.title, 'time': hhmm(s.start)}),
        ].join('  ·  '),
        [focusOn(t), done(t)],
      ),
      NowKind.later => (
        tr('Up next at {time}', {'time': hhmm(s!.start)}),
        s.title,
        tr('in {time}', {'time': durationText(s.start - minute)}),
        [if (t != null) focusOn(t) else button(tr('See the day'), LucideIcons.calendar, () => _day(context, ref), tonal: true)],
      ),
      NowKind.clear => (
        tr('Now'),
        tr('Nothing is waiting'),
        tr('Enjoy the free time, or add one thing you would be glad to have done.'),
        [button(tr('Add a task'), LucideIcons.plus, () => showCapture(context, day: ref.read(todayProvider)))],
      ),
    };
    final c = context.c;
    final doing = t != null && const {NowKind.task, NowKind.suggestion, NowKind.later}.contains(n.kind);
    final frog = doing && isFrog(t, ref.watch(todayProvider));
    return AnimatedContainer(
      duration: Motion.of(context, Motion.standard),
      padding: const EdgeInsets.all(Space.xl),
      decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(Radii.xl)),
      child: AnimatedSize(
        duration: Motion.of(context, Motion.standard),
        curve: Motion.curveOut,
        alignment: AlignmentDirectional.topStart,
        child: Swap(
          alignment: AlignmentDirectional.topStart,
          child: Column(
            key: ValueKey('${n.kind}-${t?.id}-${s?.id}-${n.run?.id}'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (frog) ...[Icon(frogIcon, size: 17, color: c.primaryText), const SizedBox(width: Space.xs)],
                  Expanded(
                    child: Text(frog ? tr('Your frog, first thing') : label, style: context.t.label.copyWith(color: c.primaryText)),
                  ),
                ],
              ),
              const SizedBox(height: Space.sm),
              Text(title, style: context.t.headline.copyWith(fontSize: 26), maxLines: 3, overflow: TextOverflow.ellipsis),
              if (detail.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Space.xs),
                  child: Text(detail, style: context.t.secondary),
                ),
              if (doing) NextStepLines(t),
              const SizedBox(height: Space.xl),
              Row(
                children: [
                  for (final (i, a) in actions.indexed) ...[if (i > 0) const SizedBox(width: Space.sm), Expanded(child: a)],
                ],
              ),
              if (doing) ...[const SizedBox(height: Space.md), HardStart(t)],
            ],
          ),
        ),
      ),
    );
  }

  void _day(BuildContext context, WidgetRef ref) {
    ref.read(planSectionProvider.notifier).go(PlanSection.day);
    context.go('/plan');
  }
}

class Priorities extends ConsumerWidget {
  const Priorities({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final all = ref.watch(prioritiesProvider).value ?? const <Task>[];
    final list = all.where((t) => t.status == TaskStatus.done ? t.completedDay == today : true).take(maxPriorities + 2).toList();
    final open = list.where((t) => t.status != TaskStatus.done).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          tr('Priorities'),
          action: open < maxPriorities ? tr('Choose') : null,
          onAction: open < maxPriorities ? () => choosePriorities(context, ref) : null,
        ),
        if (list.isEmpty)
          AppCard(
            onTap: () => choosePriorities(context, ref),
            child: Text(
              tr('Pick up to three things that would make today a good day. One of them is your frog: it goes first.'),
              style: context.t.secondary,
            ),
          )
        else
          TaskGroup(list),
      ],
    );
  }
}

/// Planned for today without a time and not a priority. A new task for today is visible the moment it is saved.
class AlsoToday extends ConsumerWidget {
  const AlsoToday({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final list = [
      for (final t in ref.watch(dayPlanProvider(today)).value?.untimed ?? const <Task>[])
        if (t.focusDay == null && t.status == TaskStatus.todo) t,
    ];
    if (list.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          tr('Also today'),
          action: list.length > 5 ? tr('All {n}', {'n': list.length}) : null,
          onAction: list.length > 5 ? () => context.go('/plan?view=today') : null,
        ),
        TaskGroup(list.take(5).toList()),
      ],
    );
  }
}

/// The newest things that were only written down, so nothing seems to vanish after saving.
class InboxPeek extends ConsumerWidget {
  const InboxPeek({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(taskListProvider(TaskFilter.inbox)).value ?? const <Task>[];
    if (list.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          tr('Inbox {n}', {'n': list.length}),
          action: tr('Sort'),
          onAction: () {
            ref.read(planSectionProvider.notifier).go(PlanSection.tasks);
            ref.read(taskFilterProvider.notifier).go(TaskFilter.inbox);
            context.go('/plan');
          },
        ),
        Anchor('today.inbox', child: TaskGroup(list.take(3).toList())),
      ],
    );
  }
}

final candidatesProvider = FutureProvider.autoDispose((ref) {
  final d = ref.watch(todayProvider);
  return ref.listOf<Task>(
    'task',
    where: "status IN ('todo','inbox')",
    order:
        "focus_day IS NOT NULL AND focus_day <= '$d' DESC, scheduled_day IS NOT NULL AND scheduled_day <= '$d' DESC, due_day IS NOT NULL AND due_day <= '${Day.add(d, 2)}' DESC, priority DESC, status = 'todo' DESC, sort_order",
  );
});

Future<void> choosePriorities(BuildContext context, WidgetRef ref) => showAppSheet<void>(
  context,
  title: tr('Up to three priorities'),
  builder: (sheet) => _PriorityPicker(
    onSave: (ids, frog) {
      Navigator.pop(sheet);
      ref.act('task.focus', {'ids': ids, 'frog': frog});
    },
  ),
);

class _PriorityPicker extends ConsumerStatefulWidget {
  const _PriorityPicker({required this.onSave});
  final void Function(List<String> ids, String? frog) onSave;
  @override
  ConsumerState<_PriorityPicker> createState() => _PriorityPickerState();
}

class _PriorityPickerState extends ConsumerState<_PriorityPicker> {
  late var ids = [
    for (final t in ref.read(prioritiesProvider).value ?? const <Task>[])
      if (t.status != TaskStatus.done) t.id,
  ];
  late String? frog = currentFrog(ref);
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PriorityList(
        ids: ids,
        frog: frog,
        onFrog: (v) => setState(() => frog = v),
        onChanged: (v) => setState(() {
          ids = v;
          frog = nextFrog(v, frog);
        }),
      ),
      const SizedBox(height: Space.lg),
      AppButton(tr('Save'), onTap: () => widget.onSave(ids, frog)),
    ],
  );
}

String? currentFrog(WidgetRef ref) {
  final today = ref.read(todayProvider);
  return ref.read(prioritiesProvider).value?.where((t) => t.status != TaskStatus.done && isFrog(t, today)).firstOrNull?.id;
}

/// The first choice becomes the frog. When it leaves the list, the next one takes its place.
String? nextFrog(List<String> ids, String? frog) => ids.contains(frog) ? frog : ids.firstOrNull;

/// With [onFrog] every chosen task can be made the frog.
class PriorityList extends ConsumerWidget {
  const PriorityList({super.key, required this.ids, required this.onChanged, this.limit = 12, this.frog, this.onFrog});
  final String? frog;
  final ValueChanged<String>? onFrog;
  final List<String> ids;
  final ValueChanged<List<String>> onChanged;
  final int limit;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(candidatesProvider).value ?? const <Task>[], today = ref.watch(todayProvider);
    void flip(Task t) {
      if (ids.contains(t.id)) return onChanged([...ids]..remove(t.id));
      if (ids.length >= maxPriorities) return toast(tr('Three is the limit. Remove one first.'));
      Feedbacks.select();
      onChanged([...ids, t.id]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tasks.isEmpty)
          Text(tr('There are no open tasks yet. Add one below.'), style: context.t.secondary)
        else
          RowGroup(
            children: [
              for (final t in tasks.take(limit))
                ListRow(
                  leading: CheckCircle(done: ids.contains(t.id), square: true, label: t.title, onTap: () => flip(t)),
                  title: t.title,
                  detail: [
                    if (t.scheduledDay != null) dayName(t.scheduledDay!, today),
                    if (t.dueDay != null) tr('Due {day}', {'day': dayName(t.dueDay!, today)}),
                    if (t.estimateMin != null) durationText(t.estimateMin!),
                    if (t.status == TaskStatus.inbox) tr('Inbox'),
                  ].join('  ·  '),
                  trailing: onFrog == null || !ids.contains(t.id)
                      ? null
                      : Anchor(
                          'priorities.frog',
                          child: AppChip(
                            tr('Frog'),
                            icon: frogIcon,
                            selected: t.id == frog,
                            semanticLabel: t.id == frog
                                ? tr('{title} is your frog', {'title': t.title})
                                : tr('Make {title} the frog', {'title': t.title}),
                            onTap: () {
                              Feedbacks.select();
                              onFrog!(t.id);
                            },
                          ),
                        ),
                  onTap: () => flip(t),
                ),
            ],
          ),
        const SizedBox(height: Space.sm),
        AppButton(
          tr('Add a task'),
          icon: LucideIcons.plus,
          kind: ButtonKind.ghost,
          onTap: () => showCapture(context, day: today),
        ),
      ],
    );
  }
}

class BudgetCard extends StatelessWidget {
  const BudgetCard(this.groups, {super.key});
  final List<GroupUse> groups;
  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push('/screentime'),
    child: Column(
      children: [
        for (final (i, g) in groups.indexed) ...[
          if (i > 0) const SizedBox(height: Space.lg),
          Row(
            children: [
              Expanded(child: Text(g.group.name, style: context.t.bodyStrong)),
              Text(
                switch (g) {
                  _ when g.used == null => tr('nothing yet'),
                  _ when g.group.limitMin == null => '≈ ${durationText(g.used!)}',
                  _ when g.used! >= g.group.limitMin! => tr('budget used'),
                  _ => tr('≈ {time} left', {'time': durationText(g.group.limitMin! - g.used!)}),
                },
                style: context.t.label.copyWith(
                  color: g.group.limitMin != null && (g.used ?? 0) >= g.group.limitMin! ? context.c.warningText : context.c.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          if (g.group.limitMin != null)
            ProgressLine(
              value: (g.used ?? 0) / (g.group.limitMin! == 0 ? 1 : g.group.limitMin!),
              color: (g.used ?? 0) >= g.group.limitMin! ? context.c.warning : context.c.calm,
              label: g.group.name,
            )
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(tr('Getting to know your normal week, no limit yet'), style: context.t.caption),
            ),
        ],
      ],
    ),
  );
}
