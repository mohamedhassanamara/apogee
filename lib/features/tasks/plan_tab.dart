import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../goals/goals_view.dart';
import '../habits/habits_view.dart';
import 'day_view.dart';
import 'task_row.dart';

enum PlanSection { tasks, day, habits, goals }

final planSectionProvider = NotifierProvider<_Section, PlanSection>(_Section.new);

class _Section extends Notifier<PlanSection> {
  @override
  PlanSection build() => PlanSection.tasks;
  void go(PlanSection s) => state = s;
}

class PlanTab extends ConsumerStatefulWidget {
  const PlanTab({super.key, this.view});

  /// Opens one part: inbox, today, upcoming, day, habits or goals.
  final String? view;
  @override
  ConsumerState<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends ConsumerState<PlanTab> {
  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(PlanTab old) {
    super.didUpdateWidget(old);
    if (old.view != widget.view) _show();
  }

  void _show() {
    final v = widget.view;
    if (v == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final filter = TaskFilter.values.where((f) => f.name == v).firstOrNull;
      ref.read(planSectionProvider.notifier).go(PlanSection.values.where((s) => s.name == v).firstOrNull ?? PlanSection.tasks);
      if (filter != null) ref.read(taskFilterProvider.notifier).go(filter);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(planSectionProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.sm),
              child: Anchor(
                'plan.tabs',
                child: SegmentedTabs<PlanSection>(
                  options: {
                    PlanSection.tasks: tr('Tasks'),
                    PlanSection.day: tr('Day'),
                    PlanSection.habits: tr('Habits'),
                    PlanSection.goals: tr('Goals'),
                  },
                  value: s,
                  onChanged: ref.read(planSectionProvider.notifier).go,
                ),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: Motion.of(context, Motion.standard),
                switchInCurve: Motion.curveOut,
                child: KeyedSubtree(
                  key: ValueKey(s),
                  child: switch (s) {
                    PlanSection.tasks => const TasksView(),
                    PlanSection.day => const DayView(),
                    PlanSection.habits => const HabitsView(),
                    PlanSection.goals => const GoalsView(),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum TaskFilter { inbox, today, upcoming, projects, someday }

final taskFilterProvider = NotifierProvider<_Filter, TaskFilter>(_Filter.new);

class _Filter extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => TaskFilter.today;
  void go(TaskFilter f) => state = f;
}

final taskListProvider = FutureProvider.family<List<Task>, TaskFilter>((ref, f) {
  final today = ref.watch(todayProvider);
  return switch (f) {
    TaskFilter.inbox => ref.listOf<Task>('task', where: "status = 'inbox'", order: 'sort_order DESC'),
    TaskFilter.today => ref.listOf<Task>(
      'task',
      where: "(scheduled_day <= ? OR focus_day = ? OR due_day <= ?) AND status = 'todo'",
      args: [today, today, today],
      order: 'scheduled_day DESC, scheduled_min IS NULL, scheduled_min, priority DESC, sort_order',
    ),
    TaskFilter.upcoming => ref.listOf<Task>(
      'task',
      where: "status = 'todo' AND (scheduled_day > ? OR (scheduled_day IS NULL AND due_day > ?))",
      args: [today, today],
      order: 'COALESCE(scheduled_day, due_day), scheduled_min IS NULL, scheduled_min, priority DESC, sort_order',
    ),
    TaskFilter.projects => ref.listOf<Task>('task', where: "status = 'todo'", order: 'priority DESC, sort_order'),
    TaskFilter.someday => ref.listOf<Task>('task', where: "status = 'someday'", order: 'sort_order DESC'),
  };
});
final _doneTodayProvider = FutureProvider.autoDispose(
  (ref) => ref.listOf<Task>(
    'task',
    where: "status = 'done' AND completed_day = ?",
    args: [ref.watch(todayProvider)],
    order: 'completed_at DESC',
  ),
);

class TasksView extends ConsumerWidget {
  const TasksView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(taskFilterProvider), today = ref.watch(todayProvider);
    final tasks = ref.watch(taskListProvider(f)).value;
    final inbox = ref.watch(taskListProvider(TaskFilter.inbox)).value?.length ?? 0;
    return CustomScrollView(
      key: PageStorageKey(f),
      slivers: [
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.md),
            child: Row(
              children: [
                for (final (v, label) in [
                  (TaskFilter.inbox, inbox == 0 ? tr('Inbox') : tr('Inbox {n}', {'n': inbox})),
                  (TaskFilter.today, tr('Today')),
                  (TaskFilter.upcoming, tr('Upcoming')),
                  (TaskFilter.projects, tr('Projects')),
                  (TaskFilter.someday, tr('Someday')),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: Space.sm),
                    child: AppChip(label, selected: v == f, onTap: () => ref.read(taskFilterProvider.notifier).go(v)),
                  ),
              ],
            ),
          ),
        ),
        if (tasks != null)
          ...switch (f) {
            TaskFilter.today => _today(context, ref, tasks, today),
            TaskFilter.upcoming => _upcoming(context, tasks, today),
            TaskFilter.projects => _projects(context, ref, tasks),
            _ => _flat(tasks, f),
          },
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }

  static Widget _pad(Widget w) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
    sliver: w,
  );
  static Widget _box(Widget w) => _pad(SliverToBoxAdapter(child: w));

  /// Long lists are lazy: thousands of rows stay smooth.
  static Widget _rows(List<Task> tasks, {bool showDay = false}) => _pad(
    DecoratedSliver(
      decoration: const BoxDecoration(),
      sliver: SliverAnimatedItems<Task>(
        items: tasks,
        idOf: (t) => t.id,
        builder: (_, t, _) => TaskRow(t, showDay: showDay),
      ),
    ),
  );

  List<Widget> _flat(List<Task> tasks, TaskFilter f) => [
    if (tasks.isEmpty)
      _box(
        f == TaskFilter.inbox
            ? EmptyState(
                icon: LucideIcons.inbox,
                title: tr('Inbox is clear'),
                body: tr('Catch thoughts with the plus button. Sort them later, or never.'),
              )
            : EmptyState(
                icon: LucideIcons.cloud,
                title: tr('Nothing parked here'),
                body: tr('Good ideas without a date can rest in Someday until you want them.'),
              ),
      )
    else
      _rows(tasks),
  ];

  List<Widget> _today(BuildContext context, WidgetRef ref, List<Task> tasks, String today) {
    final late = tasks.where((t) => t.scheduledDay != null && t.scheduledDay!.compareTo(today) < 0).toList();
    final now = tasks.where((t) => !late.contains(t)).toList();
    final done = ref.watch(_doneTodayProvider).value ?? const <Task>[];
    return [
      if (late.isNotEmpty) ...[
        _box(
          SectionHeader(
            tr('From earlier days'),
            top: Space.xs,
            action: tr('Move all to today'),
            onAction: () => ref.act('task.schedule', {
              'ids': [for (final t in late) t.id],
              'day': today,
            }),
          ),
        ),
        _rows(late, showDay: true),
        _box(SectionHeader(tr('Today'))),
      ],
      if (now.isEmpty)
        _box(
          EmptyState(
            icon: LucideIcons.sunMedium,
            title: done.isEmpty ? tr('Nothing planned yet') : tr('Today is done'),
            body: done.isEmpty
                ? tr('Pick something from your inbox or add one task you would be glad to finish.')
                : tr('Everything you planned is finished. Enjoy the rest of the day.'),
          ),
        )
      else
        _rows(now),
      if (done.isNotEmpty) ...[_box(SectionHeader(tr('Done today'))), _rows(done)],
    ];
  }

  List<Widget> _upcoming(BuildContext context, List<Task> tasks, String today) {
    if (tasks.isEmpty)
      return [
        _box(EmptyState(icon: LucideIcons.calendar, title: tr('Nothing ahead'), body: tr('Tasks with a day in the future appear here.'))),
      ];
    final by = <String, List<Task>>{};
    for (final t in tasks) {
      (by[t.scheduledDay ?? t.dueDay!] ??= []).add(t);
    }
    return [
      for (final e in by.entries) ...[
        _box(
          SectionHeader(
            dayName(e.key, today),
            top: Space.md,
            trailing: Text(dayMini(e.key), style: context.t.caption),
          ),
        ),
        _rows(e.value),
      ],
    ];
  }

  List<Widget> _projects(BuildContext context, WidgetRef ref, List<Task> tasks) {
    final projects = ref.watch(projectsProvider).value ?? const <Project>[], areas = ref.watch(areaMapProvider);
    return [
      _box(
        projects.isEmpty
            ? EmptyState(
                icon: LucideIcons.folder,
                title: tr('No projects yet'),
                body: tr('A project groups tasks that lead to one result.'),
                action: tr('New project'),
                onAction: () => context.push('/project-edit'),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RowGroup(
                    children: [
                      for (final p in projects)
                        ListRow(
                          icon: LucideIcons.folder,
                          iconColor: areaColor(context, p.color),
                          title: p.title,
                          detail: [
                            if (p.status != ProjectStatus.active) p.status == ProjectStatus.done ? tr('Finished') : tr('Paused'),
                            ?areas[p.areaId]?.name,
                            tr('{n, plural, =0{no open tasks} one{# open task} other{# open tasks}}', {
                              'n': tasks.where((t) => t.projectId == p.id).length,
                            }),
                          ].join('  ·  '),
                          chevron: true,
                          onTap: () => context.push('/project/${p.id}'),
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.md),
                  AppButton(tr('New project'), icon: LucideIcons.plus, kind: ButtonKind.tonal, onTap: () => context.push('/project-edit')),
                ],
              ),
      ),
      if (tasks.any((t) => t.projectId == null)) ...[
        _box(SectionHeader(tr('Without a project'))),
        _rows([
          for (final t in tasks)
            if (t.projectId == null) t,
        ], showDay: true),
      ],
    ];
  }
}
