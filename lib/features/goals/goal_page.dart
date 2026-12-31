import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../tasks/capture.dart';
import '../tasks/pickers.dart';
import '../tasks/task_row.dart';
import 'expedition.dart';
import 'goals_view.dart';

final _goalTasksProvider = FutureProvider.autoDispose.family<List<Task>, String>((ref, id) {
  ref.watch(revProvider('project'));
  return ref.listOf<Task>(
    'task',
    where:
        "status IN ('todo','inbox') AND (goal_id = ? OR project_id IN (SELECT id FROM projects WHERE goal_id = ? AND deleted_at IS NULL))",
    args: [id, id],
    order: 'scheduled_day IS NULL, scheduled_day, priority DESC, sort_order',
  );
});

class GoalPage extends ConsumerWidget {
  const GoalPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(goalsProvider).value;
    final g = all?.where((g) => g.goal.id == id).firstOrNull;
    if (g == null)
      return AppPage(
        children: [if (all != null) EmptyState(icon: LucideIcons.flag, title: tr('This goal is gone'), body: tr('It was deleted.'))],
      );
    final goal = g.goal, p = g.pace;
    final tasks = ref.watch(_goalTasksProvider(id)).value ?? const <Task>[];
    final habits = (ref.watch(habitsProvider).value ?? const <Habit>[]).where((h) => h.goalId == id).toList();
    final projects = (ref.watch(projectsProvider).value ?? const <Project>[]).where((x) => x.goalId == id).toList();
    return AppPage(
      title: goal.title,
      subtitle: goal.why.isEmpty ? null : goal.why,
      actions: [
        AppIconButton(LucideIcons.pencil, label: tr('Edit goal'), size: 20, onTap: () => context.push('/goal-edit?id=$id')),
        AppIconButton(LucideIcons.ellipsis, label: tr('More'), onTap: () => _menu(context, ref, goal)),
      ],
      bottomPadding: Space.xxxl,
      children: [
        Expedition(g),
        const SizedBox(height: Space.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AnimatedNumber((p.progress * 100).round(), style: context.t.number(34), format: (v) => '${v.round()}%'),
                  const Spacer(),
                  Icon(paceIcon(p.status), size: 18, color: paceColor(context, p.status)),
                  const SizedBox(width: Space.xs),
                  Text(paceText(p.status), style: context.t.bodyStrong.copyWith(color: paceColor(context, p.status))),
                ],
              ),
              const SizedBox(height: Space.md),
              ProgressLine(value: p.progress, marker: goal.deadline == null ? null : p.expected, label: tr('Progress')),
              const SizedBox(height: Space.md),
              Text(trMsg(p.explanation), style: context.t.secondary),
              if (p.perWeekNeeded != null)
                Text(
                  goal.mode == GoalMode.manual
                      ? tr('About {n} {unit} per week would reach it in time.', {'n': plain(p.perWeekNeeded!), 'unit': goal.unit})
                      : tr('About {n}% per week would reach it in time.', {'n': plain(p.perWeekNeeded!)}),
                  style: context.t.secondary,
                ),
              if (goal.mode == GoalMode.manual && goal.status == GoalStatus.active) ...[
                const SizedBox(height: Space.lg),
                AppButton(
                  tr('Update: {a} of {b} {unit}', {'a': plain(goal.currentValue), 'b': plain(goal.targetValue), 'unit': goal.unit}),
                  icon: LucideIcons.gauge,
                  kind: ButtonKind.tonal,
                  onTap: () => _update(context, ref, goal),
                ),
              ],
            ],
          ),
        ),
        SectionHeader(tr('Milestones'), action: tr('Add'), onAction: () => _milestone(context, ref, goal, null, g.milestones.length)),
        if (g.milestones.isEmpty)
          Text(tr('Milestones are the stops on the way. Three to five work well.'), style: context.t.secondary)
        else
          Anchor(
            'goal.milestones',
            child: RowGroup(
              children: [
                for (final m in g.milestones)
                  ListRow(
                    leading: CheckCircle(
                      done: m.doneAt != null,
                      label: m.title,
                      onTap: () => ref.act('milestone.set', {'id': m.id, 'done': m.doneAt == null}),
                    ),
                    title: m.title,
                    strike: m.doneAt != null,
                    detail: m.dueDay == null ? null : dayMini(m.dueDay!),
                    onTap: () => _milestone(context, ref, goal, m, 0),
                  ),
              ],
            ),
          ),
        if (projects.isNotEmpty) ...[
          SectionHeader(tr('Projects')),
          RowGroup(
            children: [
              for (final x in projects)
                ListRow(
                  icon: LucideIcons.folder,
                  iconColor: areaColor(context, x.color),
                  title: x.title,
                  chevron: true,
                  onTap: () => context.push('/project/${x.id}'),
                ),
            ],
          ),
        ],
        if (habits.isNotEmpty) ...[
          SectionHeader(tr('Habits')),
          RowGroup(
            children: [
              for (final h in habits)
                ListRow(
                  icon: iconOf(h.icon),
                  iconColor: areaColor(context, h.color),
                  title: h.title,
                  detail: tr('Strength {n}', {'n': h.strength.round()}),
                  chevron: true,
                  onTap: () => context.push('/habit/${h.id}'),
                ),
            ],
          ),
        ],
        SectionHeader(
          tr('Next tasks'),
          action: projects.isEmpty ? null : tr('Add'),
          onAction: projects.isEmpty ? null : () => showCapture(context, projectId: projects.first.id),
        ),
        if (tasks.isEmpty)
          Text(tr('Link a task or a project to this goal, and its next steps appear here.'), style: context.t.secondary)
        else
          TaskGroup(tasks.take(8).toList(), showDay: true),
      ],
    );
  }

  Future<void> _update(BuildContext context, WidgetRef ref, Goal g) async {
    final c = TextEditingController(text: plain(g.currentValue).replaceAll(',', ''));
    await showAppSheet<void>(
      context,
      title: tr('Where are you now?'),
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppField(controller: c, autofocus: true, decimal: true, suffix: g.unit),
          const SizedBox(height: Space.lg),
          AppButton(
            tr('Save'),
            onTap: () {
              final v = double.tryParse(c.text.replaceAll(',', '.'));
              if (v == null) return toastError(tr('Please enter a number'));
              Navigator.pop(sheet);
              ref.act('entity.update', {
                'type': 'goal',
                'id': g.id,
                'patch': {'currentValue': v},
              });
            },
          ),
        ],
      ),
    );
    c.dispose();
  }

  Future<void> _milestone(BuildContext context, WidgetRef ref, Goal g, Milestone? m, int order) => showAppSheet<void>(
    context,
    title: m == null ? tr('New milestone') : tr('Edit milestone'),
    builder: (_) => _MilestoneForm(goal: g, milestone: m, order: order),
  );

  Future<void> _menu(BuildContext context, WidgetRef ref, Goal g) {
    final app = ref.app;
    return showAppSheet<void>(
      context,
      title: g.title,
      builder: (sheet) {
        Widget row(IconData i, String t, String status, [String? detail]) => ListRow(
          icon: i,
          title: t,
          detail: detail,
          onTap: () {
            Navigator.pop(sheet);
            act(app, 'goal.status', {'id': g.id, 'status': status});
          },
        );
        return RowGroup(
          children: [
            if (g.status != GoalStatus.done) row(LucideIcons.flag, tr('Goal reached'), 'done'),
            if (g.status == GoalStatus.active) row(LucideIcons.pause, tr('Pause'), 'paused', tr('Keeps everything, stops the clock')),
            if (g.status != GoalStatus.active) row(LucideIcons.play, tr('Make active again'), 'active'),
            if (g.status != GoalStatus.dropped && g.status != GoalStatus.done)
              row(LucideIcons.wind, tr('Let it go'), 'dropped', tr('Changing your mind is allowed')),
            ListRow(
              icon: LucideIcons.trash2,
              danger: true,
              title: tr('Move to trash'),
              onTap: () {
                Navigator.pop(sheet);
                Navigator.pop(context);
                act(app, 'entity.delete', {'type': 'goal', 'id': g.id});
              },
            ),
          ],
        );
      },
    );
  }
}

class _MilestoneForm extends ConsumerStatefulWidget {
  const _MilestoneForm({required this.goal, this.milestone, required this.order});
  final Goal goal;
  final Milestone? milestone;
  final int order;
  @override
  ConsumerState<_MilestoneForm> createState() => _MilestoneFormState();
}

class _MilestoneFormState extends ConsumerState<_MilestoneForm> {
  late final title = TextEditingController(text: widget.milestone?.title ?? '');
  late String? due = widget.milestone?.dueDay;
  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppField(controller: title, autofocus: widget.milestone == null, hint: tr('First draft finished'), onChanged: (_) => setState(() {})),
      const SizedBox(height: Space.md),
      ListRow(
        icon: LucideIcons.calendar,
        title: due == null ? tr('No date') : dayLong(due!),
        chevron: true,
        onTap: () async {
          final v = await pickDay(context, title: tr('By when?'), today: ref.read(todayProvider), value: due);
          if (v != null) setState(() => due = v.value);
        },
      ),
      const SizedBox(height: Space.lg),
      Row(
        children: [
          if (widget.milestone != null) ...[
            Expanded(
              child: AppButton(
                tr('Delete'),
                kind: ButtonKind.danger,
                onTap: () {
                  Navigator.pop(context);
                  ref.act('entity.delete', {'type': 'milestone', 'id': widget.milestone!.id});
                },
              ),
            ),
            const SizedBox(width: Space.sm),
          ],
          Expanded(
            child: AppButton(
              tr('Save'),
              onTap: title.text.trim().isEmpty
                  ? null
                  : () async {
                      final nav = Navigator.of(context);
                      final d = {'title': title.text.trim(), 'dueDay': due};
                      final r = widget.milestone != null
                          ? await ref.patch(widget.milestone!, d)
                          : await ref.act('entity.create', {
                              'type': 'milestone',
                              'data': {...d, 'goalId': widget.goal.id, 'sortOrder': widget.order.toDouble()},
                            }, true);
                      if (r != null) nav.pop();
                    },
            ),
          ),
        ],
      ),
    ],
  );
}

/// Create or edit. Measurable by default, but never forced.
class GoalEditPage extends ConsumerStatefulWidget {
  const GoalEditPage({super.key, this.id});
  final String? id;
  @override
  ConsumerState<GoalEditPage> createState() => _GoalEditPageState();
}

class _GoalEditPageState extends ConsumerState<GoalEditPage> {
  final title = TextEditingController(),
      why = TextEditingController(),
      identity = TextEditingController(),
      start = TextEditingController(text: '0'),
      target = TextEditingController(),
      unit = TextEditingController();
  GoalMode mode = GoalMode.milestones;
  String? deadline, area;
  Goal? old;
  final stops = [TextEditingController(), TextEditingController(), TextEditingController()];

  @override
  void initState() {
    super.initState();
    old = ref.read(goalsProvider).value?.where((g) => g.goal.id == widget.id).firstOrNull?.goal;
    final g = old;
    if (g != null) {
      title.text = g.title;
      why.text = g.why;
      identity.text = g.identity ?? '';
      unit.text = g.unit;
      start.text = plain(g.startValue).replaceAll(',', '');
      target.text = plain(g.targetValue).replaceAll(',', '');
      mode = g.mode;
      deadline = g.deadline;
      area = g.areaId;
    }
  }

  @override
  void dispose() {
    for (final c in [title, why, identity, start, target, unit, ...stops]) {
      c.dispose();
    }
    super.dispose();
  }

  double? num0(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  Future<void> save() async {
    if (mode == GoalMode.manual && (num0(target) == null || num0(start) == null || num0(start) == num0(target)))
      return toastError(tr('Enter a start and a different target number'));
    final router = GoRouter.of(context);
    final data = {
      'title': title.text.trim(),
      'why': why.text.trim(),
      'identity': identity.text.trim().isEmpty ? null : identity.text.trim(),
      'mode': mode.name,
      'deadline': deadline,
      'areaId': area, //
      if (mode == GoalMode.manual) ...{'startValue': num0(start), 'targetValue': num0(target), 'unit': unit.text.trim()},
    };
    final r = old != null
        ? await ref.patch(old!, data)
        : await ref.act('goal.create', {
            'data': data..removeWhere((_, v) => v == null),
            'milestones': [
              for (final s in stops)
                if (s.text.trim().isNotEmpty) {'title': s.text.trim()},
            ],
          });
    if (r != null) router.pop();
  }

  @override
  Widget build(BuildContext context) {
    final areas = ref.watch(areasProvider).value ?? const <Area>[];
    final active = (ref.watch(goalsProvider).value ?? const []).where((g) => g.goal.status == GoalStatus.active).length;
    return AppPage(
      title: old == null ? tr('New goal') : tr('Edit goal'),
      bottom: AppButton(tr('Save'), expand: true, onTap: title.text.trim().isEmpty ? null : save),
      children: [
        if (old == null && active >= 3)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.lg),
            child: Notice(
              tr('You already follow {n} goals. You can add one more, or pause one first so each gets real attention.', {'n': active}),
            ),
          ),
        AppField(
          controller: title,
          label: tr('Goal'),
          hint: tr('Run 10 km without stopping'),
          autofocus: old == null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: Space.md),
        AppField(
          controller: why,
          label: tr('Why it matters'),
          hint: tr('A reason you will still believe on a bad day'),
          maxLines: 3,
          minLines: 1,
        ),
        const SizedBox(height: Space.md),
        AppField(controller: identity, label: tr('Who does it make you?'), hint: tr('I am a runner'), maxLength: 80),
        SectionHeader(tr('How do you measure it?')),
        SegmentedTabs<GoalMode>(
          options: {GoalMode.milestones: tr('Milestones'), GoalMode.manual: tr('Number'), GoalMode.tasks: tr('Tasks')},
          value: mode,
          onChanged: (v) => setState(() => mode = v),
        ),
        const SizedBox(height: Space.md),
        AnimatedSize(
          duration: Motion.of(context, Motion.standard),
          alignment: Alignment.topCenter,
          child: switch (mode) {
            GoalMode.manual => Row(
              children: [
                Expanded(
                  child: AppField(controller: start, label: tr('From'), decimal: true),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: AppField(controller: target, label: tr('To'), decimal: true),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: AppField(controller: unit, label: tr('Unit'), hint: tr('km')),
                ),
              ],
            ),
            GoalMode.milestones when old == null => Column(
              children: [
                for (final (i, s) in stops.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.sm),
                    child: AppField(controller: s, hint: tr('Stop {n}', {'n': i + 1}), action: TextInputAction.next),
                  ),
              ],
            ),
            GoalMode.milestones => Text(tr('Progress is the share of milestones you reached.'), style: context.t.secondary),
            GoalMode.tasks => Text(tr('Progress is the share of finished tasks linked to this goal.'), style: context.t.secondary),
          },
        ),
        SectionHeader(tr('Deadline')),
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.calendar,
              title: deadline == null ? tr('No deadline') : dayLong(deadline!),
              detail: deadline == null
                  ? tr('Add one to see whether you are on pace')
                  : tr('{n} days left', {'n': Day.diff(ref.watch(todayProvider), deadline!)}),
              chevron: true,
              onTap: () async {
                final today = ref.read(todayProvider);
                final v = await pickDay(context, title: tr('Deadline'), today: Day.add(today, 1), value: deadline);
                if (v != null) setState(() => deadline = v.value);
              },
            ),
          ],
        ),
        SectionHeader(tr('Life area')),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final a in areas)
              AppChip(
                a.name,
                icon: iconOf(a.icon),
                color: areaColor(context, a.color),
                selected: a.id == area,
                onTap: () => setState(() => area = area == a.id ? null : a.id),
              ),
            AppChip(tr('Add area'), icon: LucideIcons.plus, onTap: () => editArea(context)),
          ],
        ),
      ],
    );
  }
}
