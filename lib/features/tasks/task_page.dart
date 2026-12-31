import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../session/session_page.dart';
import 'pickers.dart';
import 'stuck.dart';
import 'task_actions.dart';

/// Saves when the field loses focus or the page closes.
class SavedField extends StatefulWidget {
  const SavedField({
    super.key,
    required this.value,
    required this.onSave,
    this.hint,
    this.label,
    this.style,
    this.maxLines = 1,
    this.required = false,
  });
  final String value;
  final ValueChanged<String> onSave;
  final String? hint, label;
  final TextStyle? style;
  final int? maxLines;
  final bool required;
  @override
  State<SavedField> createState() => _SavedFieldState();
}

class _SavedFieldState extends State<SavedField> {
  late final c = TextEditingController(text: widget.value);
  final f = FocusNode();
  @override
  void initState() {
    super.initState();
    f.addListener(() {
      if (!f.hasFocus) _save();
    });
  }

  void _save() {
    final v = c.text.trim();
    if (widget.required && v.isEmpty) {
      c.text = widget.value;
    } else if (v != widget.value) {
      widget.onSave(v);
    }
  }

  @override
  void didUpdateWidget(SavedField old) {
    super.didUpdateWidget(old);
    // Edits from the laptop appear unless someone is typing here.
    if (old.value != widget.value && !f.hasFocus) c.text = widget.value;
  }

  @override
  void deactivate() {
    if (f.hasFocus) _save();
    super.deactivate();
  }

  @override
  void dispose() {
    c.dispose();
    f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.style == null
      ? AppField(controller: c, focusNode: f, hint: widget.hint, label: widget.label, maxLines: widget.maxLines, minLines: 1)
      : TextField(
          controller: c,
          focusNode: f,
          style: widget.style,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => f.unfocus(),
          decoration: InputDecoration.collapsed(
            hintText: widget.hint,
            hintStyle: widget.style!.copyWith(color: context.c.textFaint),
          ),
        );
}

class TaskPage extends ConsumerWidget {
  const TaskPage(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(taskProvider(id));
    final t = value.value;
    if (t == null) {
      return AppPage(
        children: [
          if (value.hasValue)
            EmptyState(
              icon: LucideIcons.ghost,
              title: tr('This task is gone'),
              body: tr('It was deleted. You can still find it in the trash for 30 days.'),
            ),
        ],
      );
    }
    final today = ref.watch(todayProvider), app = ref.app;
    final areas = ref.watch(areasProvider).value ?? const <Area>[], projects = ref.watch(projectsProvider).value ?? const <Project>[];
    final goals = ref.watch(goalsProvider).value ?? const [];
    final project = ref.watch(projectMapProvider)[t.projectId], area = ref.watch(areaMapProvider)[t.areaId ?? project?.areaId];
    final subs = ref.watch(subtasksProvider(id)).value ?? const <Subtask>[];
    final done = t.status == TaskStatus.done;
    void set(Map<String, Object?> p) => ref.patch(t, p);

    return AppPage(
      actions: [AppIconButton(LucideIcons.ellipsis, label: tr('More'), onTap: () => showTaskMenu(context, ref, t))],
      bottomPadding: Space.xxxl,
      bottom: done || t.status == TaskStatus.dropped
          ? AppButton(tr('Reopen'), kind: ButtonKind.tonal, expand: true, onTap: () => act(app, 'task.reopen', {'id': id}))
          : Row(
              children: [
                Expanded(
                  child: AppButton(
                    tr('Start'),
                    icon: LucideIcons.play,
                    onTap: () => startSession(context, ref, task: t),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: AppButton(
                    tr('Done'),
                    icon: LucideIcons.check,
                    kind: ButtonKind.tonal,
                    onTap: () async {
                      final nav = Navigator.of(context);
                      if (await act(app, 'task.complete', {'id': id}) != null && nav.canPop()) nav.pop();
                    },
                  ),
                ),
              ],
            ),
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: Space.xs, end: Space.xs, bottom: Space.lg, top: Space.xs),
          child: SavedField(value: t.title, required: true, hint: tr('Task'), style: context.t.title, onSave: (v) => set({'title': v})),
        ),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            AppChip(
              t.scheduledDay == null ? tr('Plan a day') : dayName(t.scheduledDay!, today),
              icon: LucideIcons.calendar,
              selected: t.scheduledDay != null,
              onTap: () => showReschedule(context, ref, t),
            ),
            if (t.scheduledDay != null)
              AppChip(
                t.scheduledMin == null ? tr('Add a time') : hhmm(t.scheduledMin!),
                icon: LucideIcons.clock,
                selected: t.scheduledMin != null,
                removeLabel: tr('Remove the time'),
                onRemove: t.scheduledMin == null ? null : () => act(app, 'task.schedule', {'id': id, 'day': t.scheduledDay}, true),
                onTap: () async {
                  final m = await pickTime(context, title: tr('Start time'), initial: t.scheduledMin ?? 9 * 60);
                  if (m != null) await act(app, 'task.schedule', {'id': id, 'day': t.scheduledDay, 'min': m}, true);
                },
              ),
            AppChip(
              t.estimateMin == null ? tr('How long?') : durationText(t.estimateMin!),
              icon: LucideIcons.hourglass,
              selected: t.estimateMin != null,
              onTap: () async {
                final v = await pickDuration(context, value: t.estimateMin);
                if (v != null) set({'estimateMin': v.value});
              },
            ),
            AppChip(
              t.dueDay == null ? tr('Due date') : tr('Due {day}', {'day': dayName(t.dueDay!, today)}),
              icon: LucideIcons.flag,
              selected: t.dueDay != null,
              onTap: () async {
                final v = await pickDay(context, title: tr('Due date'), today: today, value: t.dueDay);
                if (v != null) set({'dueDay': v.value});
              },
            ),
          ],
        ),
        const SizedBox(height: Space.lg),
        SavedField(value: t.notes, hint: tr('Notes'), maxLines: null, onSave: (v) => set({'notes': v})),
        SectionHeader(tr('Steps')),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
          child: Column(
            children: [
              AnimatedItems<Subtask>(
                items: subs,
                idOf: (s) => s.id,
                builder: (_, s, _) => ListRow(
                  leading: CheckCircle(done: s.done, label: s.title, size: 22, onTap: () => ref.patch(s, {'done': !s.done})),
                  title: s.title,
                  strike: s.done,
                  trailing: AppIconButton(
                    LucideIcons.x,
                    label: tr('Remove step'),
                    size: 17,
                    color: context.c.textFaint,
                    onTap: () => ref.act('entity.delete', {'type': 'subtask', 'id': s.id}),
                  ),
                ),
              ),
              _AddLine(
                hint: tr('Add a step'),
                onAdd: (v) => ref.act('entity.create', {
                  'type': 'subtask',
                  'data': {'taskId': id, 'title': v, 'sortOrder': subs.length.toDouble()},
                }, true),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.lg),
        if (!done) AppButton(tr('I\'m stuck'), icon: LucideIcons.lifeBuoy, kind: ButtonKind.tonal, onTap: () => showStuck(context, ref, t)),
        MoreFold(
          children: [
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                AppChip(
                  t.priority == 0 ? tr('Priority') : priorityText(t.priority),
                  icon: LucideIcons.signal,
                  selected: t.priority > 0,
                  onTap: () async {
                    final v = await pickOne<int>(
                      context,
                      title: tr('Priority'),
                      value: t.priority,
                      options: [for (var i = 3; i >= 0; i--) (i, priorityText(i), null, null)],
                    );
                    if (v?.value != null) set({'priority': v!.value});
                  },
                ),
                AppChip(
                  t.energy == null ? tr('Energy') : energyText(t.energy!),
                  icon: LucideIcons.zap,
                  selected: t.energy != null,
                  onTap: () async {
                    final v = await pickOne<Energy>(
                      context,
                      title: tr('How much energy does it take?'),
                      value: t.energy,
                      none: tr('Not set'),
                      options: [for (final e in Energy.values.reversed) (e, energyText(e), null, null)],
                    );
                    if (v != null) set({'energy': v.value?.name});
                  },
                ),
                AppChip(
                  t.recurrence == null ? tr('Repeat') : recurrenceText(t.recurrence),
                  icon: LucideIcons.repeat,
                  selected: t.recurrence != null,
                  onTap: () async {
                    final v = await pickRecurrence(context, value: t.recurrence, day: t.scheduledDay ?? today);
                    if (v == null) return;
                    set({'recurrence': v.value});
                    if (v.value != null && t.scheduledDay == null) await act(app, 'task.schedule', {'id': id, 'day': today}, true);
                  },
                ),
              ],
            ),
            SectionHeader(tr('Belongs to')),
            RowGroup(
              children: [
                ListRow(
                  icon: LucideIcons.folder,
                  iconColor: project == null ? null : areaColor(context, project.color),
                  title: project?.title ?? tr('No project'),
                  detail: tr('Project'),
                  chevron: true,
                  onTap: () async {
                    final v = await pickOne<String>(
                      context,
                      title: tr('Project'),
                      value: t.projectId,
                      none: tr('No project'),
                      options: [
                        for (final p in projects)
                          if (p.status != ProjectStatus.done) (p.id, p.title, LucideIcons.folder, areaColor(context, p.color)),
                      ],
                    );
                    if (v != null) set({'projectId': v.value});
                  },
                ),
                ListRow(
                  icon: area == null ? LucideIcons.layers : iconOf(area.icon),
                  iconColor: area == null ? null : areaColor(context, area.color),
                  title: area?.name ?? tr('No area'),
                  detail: t.areaId == null && area != null ? tr('Area, from the project') : tr('Area'),
                  chevron: true,
                  onTap: () async {
                    final v = await pickOne<String>(
                      context,
                      title: tr('Area'),
                      value: t.areaId,
                      none: tr('No area'),
                      options: [for (final a in areas) (a.id, a.name, iconOf(a.icon), areaColor(context, a.color))],
                    );
                    if (v != null) set({'areaId': v.value});
                  },
                ),
                ListRow(
                  icon: LucideIcons.flag,
                  title: goals.where((g) => g.goal.id == (t.goalId ?? project?.goalId)).firstOrNull?.goal.title ?? tr('No goal'),
                  detail: tr('Goal'),
                  chevron: true,
                  onTap: () async {
                    final v = await pickOne<String>(
                      context,
                      title: tr('Goal'),
                      value: t.goalId,
                      none: tr('No goal'),
                      options: [
                        for (final g in goals)
                          if (g.goal.status == GoalStatus.active) (g.goal.id, g.goal.title, LucideIcons.flag, null),
                      ],
                    );
                    if (v != null) set({'goalId': v.value});
                  },
                ),
                ListRow(
                  icon: LucideIcons.hash,
                  title: t.tags.isEmpty ? tr('No tags') : t.tags.map((x) => '#$x').join('  '),
                  detail: tr('Tags'),
                  chevron: true,
                  onTap: () => showAppSheet<void>(
                    context,
                    title: tr('Tags'),
                    builder: (_) => _Tags(t.tags, onSave: (v) => set({'tags': v})),
                  ),
                ),
                ListRow(
                  icon: LucideIcons.link,
                  title: t.blockedBy.isEmpty
                      ? tr('Waits for nothing')
                      : tr('{n, plural, one{Waits for # task} other{Waits for # tasks}}', {'n': t.blockedBy.length}),
                  detail: tr('Dependencies'),
                  chevron: true,
                  onTap: () => showAppSheet<void>(context, title: tr('Do this after'), builder: (_) => _Dependencies(t)),
                ),
              ],
            ),
            if (t.scheduledMin != null) ...[
              const SizedBox(height: Space.md),
              SwitchRow(
                title: tr('Fixed time'),
                detail: tr('Suggestions never move it'),
                value: t.locked,
                onChanged: (v) => set({'locked': v}),
              ),
            ],
          ],
        ),
        const SizedBox(height: Space.lg),
        Text(
          [
            if (t.actualMin > 0) tr('{time} worked so far', {'time': durationText(t.actualMin)}),
            if (t.postponeCount > 0) tr('{n, plural, one{postponed once} other{postponed # times}}', {'n': t.postponeCount}),
            if (done && t.completedDay != null) tr('Done {day}', {'day': dayName(t.completedDay!, today)}),
          ].join('  ·  '),
          style: context.t.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Details most tasks never need.
class _AddLine extends StatefulWidget {
  const _AddLine({required this.hint, required this.onAdd});
  final String hint;
  final ValueChanged<String> onAdd;
  @override
  State<_AddLine> createState() => _AddLineState();
}

class _AddLineState extends State<_AddLine> {
  final c = TextEditingController();
  final f = FocusNode();
  @override
  void dispose() {
    c.dispose();
    f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Icon(LucideIcons.plus, size: 20, color: context.c.textFaint),
      ),
      Expanded(
        child: TextField(
          controller: c,
          focusNode: f,
          style: context.t.body,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: widget.hint,
            hintStyle: context.t.body.copyWith(color: context.c.textFaint),
          ),
          onEditingComplete: () {
            final v = c.text.trim();
            if (v.isEmpty) return f.unfocus();
            widget.onAdd(v);
            c.clear();
          },
        ),
      ),
    ],
  );
}

class _Tags extends StatefulWidget {
  const _Tags(this.value, {required this.onSave});
  final List<String> value;
  final ValueChanged<List<String>> onSave;
  @override
  State<_Tags> createState() => _TagsState();
}

class _TagsState extends State<_Tags> {
  late var tags = [...widget.value];
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          for (final t in tags) AppChip('#$t', selected: true, removeLabel: tr('Remove tag'), onRemove: () => _set([...tags]..remove(t))),
        ],
      ),
      _AddLine(hint: tr('Add a tag'), onAdd: (v) => _set({...tags, v.replaceAll(RegExp(r'[#\s]+'), '-').toLowerCase()}.toList())),
    ],
  );
  void _set(List<String> v) {
    setState(() => tags = v);
    widget.onSave(v);
  }
}

class _Dependencies extends ConsumerStatefulWidget {
  const _Dependencies(this.task);
  final Task task;
  @override
  ConsumerState<_Dependencies> createState() => _DependenciesState();
}

class _DependenciesState extends ConsumerState<_Dependencies> {
  late final Future<List<Task>> tasks = ref.app.store.list<Task>(
    where: "status IN ('todo','inbox') AND id <> ?",
    args: [widget.task.id],
    order: 'project_id = ? DESC, sort_order'.replaceFirst('?', "'${widget.task.projectId ?? ''}'"),
    limit: 200,
  );
  late var chosen = {...widget.task.blockedBy};
  var filter = '';
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: tasks,
    builder: (context, s) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppField(hint: tr('Find a task'), onChanged: (v) => setState(() => filter = v.toLowerCase())),
        const SizedBox(height: Space.sm),
        for (final t in (s.data ?? const <Task>[]).where((t) => chosen.contains(t.id) || t.title.toLowerCase().contains(filter)).take(30))
          ListRow(
            leading: CheckCircle(done: chosen.contains(t.id), square: true, label: t.title, onTap: () => toggle(t)),
            title: t.title,
            onTap: () => toggle(t),
          ),
      ],
    ),
  );

  Future<void> toggle(Task t) async {
    final next = {...chosen};
    if (!next.add(t.id)) next.remove(t.id);
    if (await ref.patch(widget.task, {'blockedBy': next.toList()}) != null) setState(() => chosen = next);
  }
}
