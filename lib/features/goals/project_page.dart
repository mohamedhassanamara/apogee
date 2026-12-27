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
import 'goals_view.dart';

final _tasksProvider = FutureProvider.autoDispose.family<List<Task>, String>(
  (ref, id) => ref.listOf<Task>(
    'task',
    where: "project_id = ? AND status <> 'dropped'",
    args: [id],
    order: "status = 'done', scheduled_day IS NULL, scheduled_day, priority DESC, sort_order",
  ),
);

class ProjectPage extends ConsumerWidget {
  const ProjectPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(projectMapProvider)[id], tasks = ref.watch(_tasksProvider(id)).value ?? const <Task>[];
    if (p == null)
      return AppPage(
        children: [EmptyState(icon: LucideIcons.folder, title: tr('This project is gone'), body: tr('It was deleted.'))],
      );
    final open = tasks.where((t) => t.status != TaskStatus.done).toList(), done = tasks.where((t) => t.status == TaskStatus.done).toList();
    final left = open.fold<int>(0, (s, t) => s + (t.estimateMin ?? 0));
    return AppPage(
      title: p.title,
      subtitle: p.notes.isEmpty ? null : p.notes,
      actions: [AppIconButton(LucideIcons.pencil, label: tr('Edit project'), size: 20, onTap: () => context.push('/project-edit?id=$id'))],
      bottom: AppButton(
        tr('Add task'),
        icon: LucideIcons.plus,
        expand: true,
        onTap: () => showCapture(context, projectId: id),
      ),
      children: [
        ProgressLine(value: tasks.isEmpty ? 0 : done.length / tasks.length, color: areaColor(context, p.color), label: tr('Progress')),
        const SizedBox(height: Space.sm),
        Text(
          [
            tr('{a} of {b} done', {'a': done.length, 'b': tasks.length}),
            if (left > 0) tr('about {time} left', {'time': durationText(left)}),
          ].join('  ·  '),
          style: context.t.caption,
        ),
        const SizedBox(height: Space.lg),
        if (open.isEmpty)
          EmptyState(icon: LucideIcons.folder, title: tr('No open tasks'), body: tr('What is the next small step?'))
        else
          TaskGroup(open, showDay: true, showProject: false),
        if (done.isNotEmpty) ...[SectionHeader(tr('Done')), TaskGroup(done.take(20).toList(), showProject: false)],
      ],
    );
  }
}

class ProjectEditPage extends ConsumerStatefulWidget {
  const ProjectEditPage({super.key, this.id});
  final String? id;
  @override
  ConsumerState<ProjectEditPage> createState() => _ProjectEditPageState();
}

class _ProjectEditPageState extends ConsumerState<ProjectEditPage> {
  late final Project? old = ref.read(projectMapProvider)[widget.id];
  late final title = TextEditingController(text: old?.title ?? ''), notes = TextEditingController(text: old?.notes ?? '');
  late int color = old?.color ?? 1;
  late String? area = old?.areaId, goal = old?.goalId;
  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final areas = ref.watch(areasProvider).value ?? const <Area>[], goals = ref.watch(goalsProvider).value ?? const [];
    return AppPage(
      title: old == null ? tr('New project') : tr('Edit project'),
      bottom: AppButton(
        tr('Save'),
        expand: true,
        onTap: title.text.trim().isEmpty
            ? null
            : () async {
                final router = GoRouter.of(context);
                final data = {'title': title.text.trim(), 'notes': notes.text.trim(), 'color': color, 'areaId': area, 'goalId': goal};
                final r = old == null ? await ref.act('entity.create', {'type': 'project', 'data': data}) : await ref.patch(old!, data);
                if (r != null) router.pop();
              },
      ),
      children: [
        AppField(
          controller: title,
          label: tr('Project'),
          hint: tr('What will exist when it is finished?'),
          autofocus: old == null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: Space.md),
        AppField(controller: notes, label: tr('Notes'), maxLines: 5, minLines: 1),
        SectionHeader(tr('Colour')),
        ColorPicker(value: color, onChanged: (v) => setState(() => color = v)),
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
        SectionHeader(tr('Goal')),
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.flag,
              title: goals.where((g) => g.goal.id == goal).firstOrNull?.goal.title ?? tr('No goal'),
              chevron: true,
              onTap: () async {
                final v = await pickOne<String>(
                  context,
                  title: tr('Goal'),
                  value: goal,
                  none: tr('No goal'),
                  options: [
                    for (final g in goals)
                      if (g.goal.status == GoalStatus.active) (g.goal.id, g.goal.title, LucideIcons.flag, null),
                  ],
                );
                if (v != null) setState(() => goal = v.value);
              },
            ),
          ],
        ),
        if (old != null) ...[
          SectionHeader(tr('Status')),
          SegmentedTabs<ProjectStatus>(
            options: {ProjectStatus.active: tr('Active'), ProjectStatus.paused: tr('Paused'), ProjectStatus.done: tr('Finished')},
            value: ref.watch(projectMapProvider)[old!.id]?.status ?? old!.status,
            onChanged: (v) => ref.patch(old!, {'status': v.name}),
          ),
          const SizedBox(height: Space.xl),
          AppButton(
            tr('Move to trash'),
            kind: ButtonKind.danger,
            onTap: () {
              context
                ..pop()
                ..pop();
              ref.act('entity.delete', {'type': 'project', 'id': old!.id});
            },
          ),
        ],
      ],
    );
  }
}
