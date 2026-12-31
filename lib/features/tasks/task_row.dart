import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/tasks/planner.dart' show isStuck;
import '../../domain/time/day.dart';
import '../today/ready.dart' show frogIcon, isFrog;
import 'stuck.dart';
import 'task_actions.dart';

/// One task in any list. The check settles first, then the row leaves.
class TaskRow extends ConsumerStatefulWidget {
  const TaskRow(this.task, {super.key, this.showDay = false, this.showProject = true, this.star = false});
  final Task task;
  final bool showDay, showProject, star;
  @override
  ConsumerState<TaskRow> createState() => _TaskRowState();
}

class _TaskRowState extends ConsumerState<TaskRow> {
  bool? _optimistic;
  Task get t => widget.task;
  bool get done => _optimistic ?? t.status == TaskStatus.done;

  @override
  void didUpdateWidget(TaskRow old) {
    super.didUpdateWidget(old);
    if (old.task.status != t.status) _optimistic = null;
  }

  Future<void> _toggle() async {
    final to = !done;
    setState(() => _optimistic = to);
    Feedbacks.select();
    final app = ref.app;
    if (to) await Future<void>.delayed(Motion.of(context, Motion.emphasized));
    final r = await act(app, to ? 'task.complete' : 'task.reopen', {'id': t.id});
    if (r == null && mounted) setState(() => _optimistic = null);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, today = ref.watch(todayProvider);
    final project = widget.showProject ? ref.watch(projectMapProvider)[t.projectId] : null;
    final late = t.dueDay != null && t.dueDay!.compareTo(today) < 0 && !done;
    final frog = isFrog(t, t.completedDay ?? today);
    final meta = <(String, Color)>[
      if (frog) (tr('Frog'), c.primaryText),
      if (widget.showDay && t.scheduledDay != null)
        (dayName(t.scheduledDay!, today), t.scheduledDay!.compareTo(today) < 0 && !done ? c.warningText : c.textMuted),
      if (t.scheduledMin != null) (hhmm(t.scheduledMin!), c.textMuted),
      if (t.estimateMin != null) (durationText(t.estimateMin!), c.textMuted),
      if (t.dueDay != null)
        (
          late ? tr('Overdue since {day}', {'day': dayMini(t.dueDay!)}) : tr('Due {day}', {'day': dayName(t.dueDay!, today)}),
          late ? c.dangerText : c.textMuted,
        ),
      if (project != null) (project.title, c.textMuted),
      for (final x in t.tags.take(2)) ('#$x', c.textFaint),
    ];
    final prio = [null, c.calmText, c.warningText, c.primaryText][t.priority.clamp(0, 3)];
    return Dismissible(
      key: ValueKey('swipe-${t.id}'),
      confirmDismiss: (d) async {
        if (d == DismissDirection.startToEnd) {
          unawaited(_toggle());
        } else {
          await showReschedule(context, ref, t);
        }
        return false;
      },
      background: _Swipe(LucideIcons.check, tr('Done'), c.successSoft, c.successText, AlignmentDirectional.centerStart),
      secondaryBackground: _Swipe(LucideIcons.calendarClock, tr('Move'), c.calmSoft, c.calmText, AlignmentDirectional.centerEnd),
      child: Pressable(
        scale: 0.985,
        semanticLabel: '${t.title}${meta.isEmpty ? '' : ', ${meta.map((m) => m.$1).join(', ')}'}',
        onTap: () => context.push('/task/${t.id}'),
        onLongPress: () => showTaskMenu(context, ref, t),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.xs, Space.sm, Space.xs),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Row(
              children: [
                CheckCircle(
                  done: done,
                  label: done ? tr('Reopen {title}', {'title': t.title}) : tr('Complete {title}', {'title': t.title}),
                  onTap: _toggle,
                  color: prio,
                ),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: Motion.quick,
                          style: context.t.bodyStrong.copyWith(
                            color: done ? c.textFaint : c.text,
                            decoration: done ? TextDecoration.lineThrough : null,
                            decorationColor: c.textFaint,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          child: Text(t.title),
                        ),
                        if (meta.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  for (final (i, m) in meta.indexed)
                                    TextSpan(
                                      text: i == 0 ? m.$1 : '  ·  ${m.$1}',
                                      style: TextStyle(color: m.$2),
                                    ),
                                ],
                              ),
                              style: context.t.caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (isStuck(t))
                  AppIconButton(
                    LucideIcons.lifeBuoy,
                    label: tr('Postponed {n} times, decide what to do', {'n': t.postponeCount}),
                    color: c.warningText,
                    onTap: () => showStuck(context, ref, t),
                  )
                else if (t.recurrence != null)
                  Icon(LucideIcons.repeat, size: 15, color: c.textFaint, semanticLabel: tr('Repeats'))
                else if (t.locked)
                  Icon(LucideIcons.lock, size: 15, color: c.textFaint, semanticLabel: tr('Fixed time')),
                if (frog)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: Space.sm),
                    child: ExcludeSemantics(child: Icon(frogIcon, size: 17, color: c.primaryText)),
                  )
                else if (widget.star && t.focusDay != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: Space.sm),
                    child: Icon(LucideIcons.star, size: 16, color: c.primaryText, semanticLabel: tr('Priority today')),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Swipe extends StatelessWidget {
  const _Swipe(this.icon, this.label, this.color, this.ink, this.at);
  final IconData icon;
  final String label;
  final Color color, ink;
  final AlignmentDirectional at;
  @override
  Widget build(BuildContext context) => Container(
    alignment: at,
    padding: const EdgeInsets.symmetric(horizontal: Space.xl),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Radii.md)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: ink, size: 20),
        const SizedBox(width: Space.sm),
        Text(label, style: context.t.label.copyWith(color: ink)),
      ],
    ),
  );
}

/// A card full of tasks with a friendly empty state.
class TaskGroup extends StatelessWidget {
  const TaskGroup(this.tasks, {super.key, this.showDay = false, this.showProject = true, this.star = false});
  final List<Task> tasks;
  final bool showDay, showProject, star;
  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
    child: AnimatedItems<Task>(
      items: tasks,
      idOf: (t) => t.id,
      builder: (_, t, _) => TaskRow(t, key: ValueKey(t.id), showDay: showDay, showProject: showProject, star: star),
    ),
  );
}
