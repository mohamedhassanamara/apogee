import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/read/views.dart';
import '../../domain/entities/entities.dart';
import '../../domain/tasks/planner.dart';
import '../../domain/time/day.dart';
import 'pickers.dart';
import 'task_actions.dart';
import 'task_row.dart';

final _dayProvider = NotifierProvider.autoDispose<_Day, String>(_Day.new);

class _Day extends Notifier<String> {
  @override
  String build() => ref.watch(todayProvider);
  void go(String d) => state = d;
}

class DayView extends ConsumerWidget {
  const DayView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(_dayProvider), today = ref.watch(todayProvider);
    final plan = ref.watch(dayPlanProvider(day)).value;
    final start = Day.weekStart(day);
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, 120),
      children: [
        Row(
          children: [
            AppIconButton(
              LucideIcons.chevronLeft,
              label: tr('Previous week'),
              onTap: () => ref.read(_dayProvider.notifier).go(Day.add(day, -7)),
            ),
            for (final d in Day.range(start, Day.add(start, 6)))
              Expanded(
                child: Pressable(
                  semanticLabel: dayLong(d),
                  excludeChildSemantics: true,
                  selected: d == day,
                  onTap: () {
                    Feedbacks.select();
                    ref.read(_dayProvider.notifier).go(d);
                  },
                  child: AnimatedContainer(
                    duration: Motion.of(context, Motion.quick),
                    height: 56,
                    decoration: BoxDecoration(
                      color: d == day ? context.c.primary : context.c.primary.withValues(alpha: 0),
                      borderRadius: BorderRadius.circular(Radii.md),
                    ),
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.2,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            weekdayLetter(Day.weekday(d)),
                            style: context.t.caption.copyWith(color: d == day ? context.c.onPrimary : context.c.textFaint),
                          ),
                          Text(
                            '${Day.parse(d).day}',
                            style: context.t.label.copyWith(
                              color: d == day ? context.c.onPrimary : (d == today ? context.c.primaryText : context.c.text),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            AppIconButton(
              LucideIcons.chevronRight,
              label: tr('Next week'),
              onTap: () => ref.read(_dayProvider.notifier).go(Day.add(day, 7)),
            ),
          ],
        ),
        const SizedBox(height: Space.md),
        if (plan != null) ...[
          Row(
            children: [
              Expanded(child: Text(dayLong(day), style: context.t.headline)),
              if (day.compareTo(today) >= 0)
                AppIconButton(LucideIcons.ellipsis, label: tr('More for this day'), onTap: () => _more(context, ref, day)),
            ],
          ),
          CapacityLine(plan),
          const SizedBox(height: Space.lg),
          if (plan.slots.isEmpty && plan.untimed.isEmpty)
            EmptyState(icon: LucideIcons.calendar, title: tr('Nothing planned'), body: tr('Give a task this day, or keep it free.'))
          else ...[
            if (plan.untimed.isNotEmpty) TaskGroup(plan.untimed),
            if (plan.slots.isNotEmpty) ...[
              SectionHeader(tr('With a time'), top: plan.untimed.isEmpty ? 0 : Space.xl),
              Timeline(plan, showNow: day == today),
            ],
          ],
          if (day == today) const _Earlier(),
          _Ahead(day),
        ],
      ],
    );
  }

  void _more(BuildContext context, WidgetRef ref, String day) => showAppSheet<void>(
    context,
    title: dayLong(day),
    builder: (sheet) => RowGroup(
      children: [
        ListRow(
          icon: LucideIcons.wandSparkles,
          title: tr('Find times for my tasks'),
          detail: tr('You see the suggestion first'),
          onTap: () {
            Navigator.pop(sheet);
            showAutoPlan(context, ref, day);
          },
        ),
        ListRow(
          icon: LucideIcons.calendarPlus,
          title: tr('Add an appointment'),
          detail: tr('Time that is already taken'),
          onTap: () {
            Navigator.pop(sheet);
            editBlock(context, ref, day: day);
          },
        ),
      ],
    ),
  );
}

/// Planned for a day that has passed.
class _Earlier extends ConsumerWidget {
  const _Earlier();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final late = ref.watch(_earlierProvider).value ?? const <Task>[], today = ref.watch(todayProvider);
    if (late.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          tr('From earlier days'),
          action: tr('Move to today'),
          onAction: () => ref.act('task.schedule', {
            'ids': [for (final t in late) t.id],
            'day': today,
          }),
        ),
        TaskGroup(late, showDay: true),
      ],
    );
  }
}

final _earlierProvider = FutureProvider.autoDispose(
  (ref) => ref.listOf<Task>(
    'task',
    where: "status = 'todo' AND scheduled_day < ?",
    args: [ref.watch(todayProvider)],
    order: 'scheduled_day DESC, priority DESC, sort_order',
  ),
);

final _aheadProvider = FutureProvider.autoDispose.family<List<Task>, String>(
  (ref, day) => ref.listOf<Task>(
    'task',
    where: "status = 'todo' AND scheduled_day > ? AND scheduled_day <= ?",
    args: [day, Day.add(day, 14)],
    order: 'scheduled_day, scheduled_min IS NULL, scheduled_min, priority DESC, sort_order',
  ),
);

/// What follows after the open day, as a short list.
class _Ahead extends ConsumerWidget {
  const _Ahead(this.day);
  final String day;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.watch(_aheadProvider(day)).value ?? const <Task>[];
    if (l.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [SectionHeader(tr('After that')), TaskGroup(l.take(8).toList(), showDay: true)],
    );
  }
}

/// How much is planned against how much really fits, and what to move when it does not.
class CapacityLine extends ConsumerWidget {
  const CapacityLine(this.plan, {super.key});
  final DayPlan plan;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = plan.capacity;
    if (k.overMin == 0) {
      return Text(tr('about {time} still free', {'time': durationText(k.freeMin - k.plannedMin)}), style: context.t.secondary);
    }
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: Notice(
        tr('Too much for this day, by about {time}.', {'time': durationText(k.overMin)}),
        tone: NoticeTone.warning,
        icon: LucideIcons.hourglass,
        action: k.moveIds.isEmpty
            ? null
            : tr('{n, plural, one{Move # task to the next day} other{Move # tasks to the next day}}', {'n': k.moveIds.length}),
        onAction: () => ref.act('task.schedule', {'ids': k.moveIds, 'day': Day.add(plan.day, 1)}),
      ),
    );
  }
}

/// The day from top to bottom. Past items step back, the present is marked.
class Timeline extends ConsumerWidget {
  const Timeline(this.plan, {super.key, this.showNow = false, this.compact = false});
  final DayPlan plan;
  final bool showNow, compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final minute = showNow ? ref.watch(minuteProvider) : -1;
    final done = {for (final r in ref.watch(todayRunsProvider).value ?? const <RoutineRun>[]) r.routineId};
    var slots = plan.slots;
    if (compact && showNow) {
      final ahead = slots.where((s) => s.end > minute).toList();
      slots = ahead.take(5).toList();
    }
    if (slots.isEmpty) {
      return AppCard(child: Text(tr('Nothing with a fixed time is left today.'), style: context.t.secondary));
    }
    final nowAt = slots.indexWhere((s) => s.start > minute);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.sm, Space.sm),
      child: Column(
        children: [
          for (final (i, s) in slots.indexed) ...[
            if (showNow && i == nowAt) _NowLine(minute),
            _SlotRow(
              s,
              past: showNow && s.end <= minute,
              active: showNow && s.start <= minute && s.end > minute,
              done: s.task?.status == TaskStatus.done || (showNow && s.kind == 'routine' && done.contains(s.id)),
              day: plan.day,
            ),
          ],
          if (showNow && nowAt < 0 && !compact) _NowLine(minute),
        ],
      ),
    );
  }
}

class _NowLine extends StatelessWidget {
  const _NowLine(this.minute);
  final int minute;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.xs),
    child: Row(
      children: [
        SizedBox(
          width: 50,
          child: Text(
            hhmm(minute),
            style: context.t.caption.copyWith(color: context.c.primaryText, fontWeight: FontWeight.w700),
          ),
        ),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: context.c.primary, shape: BoxShape.circle),
        ),
        Expanded(child: Container(height: 2, color: context.c.primary)),
        const SizedBox(width: Space.sm),
      ],
    ),
  );
}

class _SlotRow extends ConsumerWidget {
  const _SlotRow(this.s, {required this.past, required this.active, required this.done, required this.day});
  final Slot s;
  final bool past, active, done;
  final String day;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final project = ref.watch(projectMapProvider)[s.task?.projectId];
    final color = switch (s.kind) {
      'task' => project == null ? c.primary : areaColor(context, project.color),
      'routine' => c.calm,
      _ => c.lineStrong,
    };
    return Pressable(
      scale: 0.985,
      semanticLabel: '${span(s.start, s.end)}, ${s.title}${done ? ', ${tr('done')}' : ''}',
      excludeChildSemantics: true,
      onTap: () => switch (s.kind) {
        'task' => context.push('/task/${s.id}'),
        'routine' => context.push('/routine/${s.id}'),
        _ => editBlock(context, ref, day: day, block: s.block),
      },
      onLongPress: s.task == null ? null : () => showTaskMenu(context, ref, s.task!),
      child: AnimatedOpacity(
        duration: Motion.standard,
        opacity: past || done ? 0.55 : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 50,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(hhmm(s.start), style: context.t.caption),
                  ),
                ),
                Container(
                  width: 4,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.title,
                          style: context.t.bodyStrong.copyWith(
                            decoration: done ? TextDecoration.lineThrough : null,
                            color: active ? c.primaryText : null,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          [durationText(s.end - s.start), ?project?.title, if (s.kind == 'routine') tr('Routine')].join('  ·  '),
                          style: context.t.caption,
                        ),
                      ],
                    ),
                  ),
                ),
                if (done)
                  Padding(
                    padding: const EdgeInsets.all(Space.sm),
                    child: Icon(LucideIcons.check, size: 18, color: c.successText),
                  )
                else if (s.fixed && s.kind != 'routine')
                  Padding(
                    padding: const EdgeInsets.all(Space.sm),
                    child: Icon(LucideIcons.lock, size: 15, color: c.textFaint),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> editBlock(BuildContext context, WidgetRef ref, {required String day, TimeBlock? block}) => showAppSheet<void>(
  context,
  title: block == null ? tr('New appointment') : tr('Edit appointment'),
  builder: (_) => _BlockForm(day: day, block: block),
);

class _BlockForm extends ConsumerStatefulWidget {
  const _BlockForm({required this.day, this.block});
  final String day;
  final TimeBlock? block;
  @override
  ConsumerState<_BlockForm> createState() => _BlockFormState();
}

class _BlockFormState extends ConsumerState<_BlockForm> {
  late final title = TextEditingController(text: widget.block?.title ?? '');
  late int start = widget.block?.startMin ?? ((ref.read(minuteProvider) ~/ 30 + 1) * 30).clamp(0, 1410);
  late int length = widget.block == null ? 60 : widget.block!.endMin - widget.block!.startMin;
  late bool locked = widget.block?.locked ?? true;
  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final nav = Navigator.of(context);
    final data = {'title': title.text.trim(), 'startMin': start, 'endMin': start + length, 'locked': locked};
    final r = widget.block == null
        ? await ref.act('entity.create', {
            'type': 'timeBlock',
            'data': {...data, 'day': widget.day, 'kind': 'event'},
          })
        : await ref.patch(widget.block!, data);
    if (r != null) nav.pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppField(controller: title, autofocus: widget.block == null, hint: tr('Lunch, meeting, travel'), onChanged: (_) => setState(() {})),
      const SizedBox(height: Space.md),
      RowGroup(
        children: [
          ListRow(
            icon: LucideIcons.clock,
            title: tr('Starts at {time}', {'time': hhmm(start)}),
            chevron: true,
            onTap: () async {
              final v = await pickTime(context, title: tr('Start time'), initial: start % 1440);
              if (v != null) setState(() => start = v);
            },
          ),
          ListRow(
            icon: LucideIcons.hourglass,
            title: tr('Lasts {time}', {'time': durationText(length)}),
            chevron: true,
            onTap: () async {
              final v = await pickDuration(context, value: length, title: tr('How long?'), clearable: false);
              if (v?.value != null) setState(() => length = v!.value!);
            },
          ),
        ],
      ),
      const SizedBox(height: Space.sm),
      SwitchRow(title: tr('Fixed'), detail: tr('Suggestions never move it'), value: locked, onChanged: (v) => setState(() => locked = v)),
      const SizedBox(height: Space.lg),
      Row(
        children: [
          if (widget.block != null) ...[
            Expanded(
              child: AppButton(
                tr('Delete'),
                kind: ButtonKind.danger,
                onTap: () {
                  Navigator.pop(context);
                  ref.act('entity.delete', {'type': 'timeBlock', 'id': widget.block!.id});
                },
              ),
            ),
            const SizedBox(width: Space.sm),
          ],
          Expanded(child: AppButton(tr('Save'), onTap: title.text.trim().isEmpty ? null : save)),
        ],
      ),
    ],
  );
}

/// Preview first. Every placement says why, and nothing changes before "Use this plan".
Future<void> showAutoPlan(BuildContext context, WidgetRef ref, String day, {bool week = false}) async {
  final app = ref.app, views = ref.read(viewsProvider);
  final plan = await views.autoPlan(from: day, to: week ? Day.add(day, 6) : day);
  final titles = {for (final t in await app.store.list<Task>(where: "status IN ('todo','inbox')")) t.id: t.title};
  if (!context.mounted) return;
  if (plan.placed.isEmpty) {
    toast(plan.unplaced.isEmpty ? tr('Everything already has a time.') : trMsg(plan.unplaced.values.first));
    return;
  }
  await showAppSheet<void>(
    context,
    title: tr('Suggested plan'),
    builder: (_) => AutoPlanPreview(
      plan,
      titles: titles,
      onUse: (p) => act(app, 'plan.apply', {
        'placements': [for (final x in p) x.toJson()],
      }),
    ),
  );
}

class AutoPlanPreview extends StatefulWidget {
  const AutoPlanPreview(this.plan, {super.key, required this.titles, required this.onUse});
  final PlanResult plan;
  final Map<String, String> titles;
  final ValueChanged<List<Placement>> onUse;
  @override
  State<AutoPlanPreview> createState() => _AutoPlanPreviewState();
}

class _AutoPlanPreviewState extends State<AutoPlanPreview> {
  late final keep = {for (final p in widget.plan.placed) p.taskId};
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RowGroup(
        children: [
          for (final p in widget.plan.placed)
            ListRow(
              leading: CheckCircle(
                done: keep.contains(p.taskId),
                square: true,
                label: widget.titles[p.taskId] ?? '',
                onTap: () => _flip(p.taskId),
              ),
              title: widget.titles[p.taskId] ?? '',
              detail: '${span(p.start, p.end)}  ·  ${trMsg(p.reason)}',
              onTap: () => _flip(p.taskId),
            ),
        ],
      ),
      if (widget.plan.unplaced.isNotEmpty) ...[
        SectionHeader(tr('Did not fit')),
        for (final e in widget.plan.unplaced.entries.take(8))
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xs),
            child: Text('${widget.titles[e.key] ?? ''}: ${trMsg(e.value)}', style: context.t.secondary),
          ),
      ],
      const SizedBox(height: Space.lg),
      AppButton(
        tr('Use this plan'),
        onTap: keep.isEmpty
            ? null
            : () {
                Navigator.pop(context);
                widget.onUse([
                  for (final p in widget.plan.placed)
                    if (keep.contains(p.taskId)) p,
                ]);
              },
      ),
    ],
  );
  void _flip(String id) => setState(() => keep.contains(id) ? keep.remove(id) : keep.add(id));
}
