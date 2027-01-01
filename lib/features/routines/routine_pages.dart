import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/services.dart';
import '../../core/ui.dart';
import '../../domain/content/templates.dart';
import '../../domain/entities/entities.dart';
import '../../domain/routines/player.dart';
import '../../domain/sleep/sleep.dart';
import '../../domain/time/day.dart';
import '../habits/habits_view.dart';
import '../tasks/pickers.dart';

String secText(int sec) => sec < 60 || sec % 60 != 0 ? '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')}' : durationText(sec ~/ 60);

/// Clock minute a routine begins on [day], or null when it is started by hand.
int? startMinute(Routine r, List<RoutineStep> steps, DayPlanTimes t) => switch (r.trigger) {
  RoutineTrigger.clock => r.triggerMin,
  RoutineTrigger.afterWake => t.wake + r.triggerMin,
  RoutineTrigger.beforeBed => t.bed - (RoutinePlayer.totalSec(steps, RunVersion.full) / 60).ceil() - r.triggerMin,
  RoutineTrigger.manual => null,
};

class DayPlanTimes {
  const DayPlanTimes(this.wake, this.bed);
  final int wake, bed;
}

final dayTimesProvider = Provider<DayPlanTimes>((ref) {
  final plan = ref.watch(sleepPlanProvider).value ?? const SleepPlan(id: 'x', freeDays: [6, 7]);
  final today = ref.watch(todayProvider), age = ref.watch(settingsProvider).age;
  return DayPlanTimes(SleepEngine.nightFor(plan, today, age).wakeMin, 1440 + SleepEngine.nightFor(plan, Day.add(today, 1), age).bedOffset);
});

class RoutineNewPage extends ConsumerWidget {
  const RoutineNewPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPage(
    title: tr('New routine'),
    subtitle: tr('Start from a template. Every step can be changed.'),
    bottom: AppButton(
      tr('Start empty'),
      icon: LucideIcons.pencil,
      kind: ButtonKind.tonal,
      expand: true,
      onTap: () => context.pushReplacement('/routine-edit'),
    ),
    children: [
      for (final (n, t) in routineTemplates.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.md),
          child: Anchor(
            n == 0 ? 'routines.ideas' : '',
            child: AppCard(
              onTap: () => context.pushReplacement('/routine-edit?template=${t.key}'),
              child: Row(
                children: [
                  IconBadge(routineIcon(t.kind), color: context.c.calmText),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(trMsg(t.title), style: context.t.section),
                        const SizedBox(height: 2),
                        Text(trMsg(t.detail), style: context.t.secondary),
                        const SizedBox(height: Space.xs),
                        Text(
                          tr('{full} full, {short} short', {
                            'full': durationText(t.steps.fold<int>(0, (s, x) => s + x.min)),
                            'short': durationText(t.steps.where((x) => !x.optional).fold<int>(0, (s, x) => s + x.short)),
                          }),
                          style: context.t.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

class RoutinePage extends ConsumerWidget {
  const RoutinePage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(routinesProvider).value;
    final r = all?.where((r) => r.id == id).firstOrNull;
    if (r == null)
      return AppPage(
        children: [
          if (all != null) EmptyState(icon: LucideIcons.listChecks, title: tr('This routine is gone'), body: tr('It was deleted.')),
        ],
      );
    final steps = ref.watch(stepsProvider).value?[id] ?? const <RoutineStep>[];
    final full = RoutinePlayer.totalSec(steps, RunVersion.full), short = RoutinePlayer.totalSec(steps, RunVersion.short);
    final start = startMinute(r, steps, ref.watch(dayTimesProvider)), now = ref.watch(minuteProvider);
    final end = start == null ? null : start + (full / 60).ceil();
    final late = start != null && now > start + 5 && now < start + 180;
    // The moment the routine was meant to be over is what still has to fit.
    final fits = late ? RoutinePlayer.fitting(steps, (end! - now) * 60) : RunVersion.full;
    return AppPage(
      title: r.title,
      subtitle: [triggerText(r), if (r.days.isNotEmpty) r.days.map(weekdayName).join(', ')].join('  ·  '),
      actions: [
        AppIconButton(LucideIcons.pencil, size: 20, label: tr('Edit routine'), onTap: () => context.push('/routine-edit?id=$id')),
        AppIconButton(
          LucideIcons.trash2,
          size: 20,
          label: tr('Move to trash'),
          onTap: () {
            context.pop();
            ref.act('entity.delete', {'type': 'routine', 'id': id});
          },
        ),
      ],
      bottom: steps.isEmpty
          ? AppButton(tr('Add steps'), expand: true, onTap: () => context.push('/routine-edit?id=$id'))
          : Row(
              children: [
                if (short > 0 && short < full) ...[
                  Expanded(
                    child: AppButton(
                      tr('Short, {time}', {'time': secText(short)}),
                      kind: fits == RunVersion.full ? ButtonKind.tonal : ButtonKind.primary,
                      onTap: () => startRoutine(context, ref, id, RunVersion.short),
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                ],
                Expanded(
                  child: Anchor(
                    'routine.start',
                    child: AppButton(
                      tr('Start, {time}', {'time': secText(full)}),
                      kind: fits == RunVersion.full ? ButtonKind.primary : ButtonKind.tonal,
                      onTap: () => startRoutine(context, ref, id, RunVersion.full),
                    ),
                  ),
                ),
              ],
            ),
      children: [
        if (late && fits != RunVersion.full)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.lg),
            child: Notice(
              fits == RunVersion.short
                  ? tr('It is a little later than planned. The short version still ends on time.')
                  : tr('The planned time is nearly over. The short version still counts.'),
              icon: LucideIcons.clock,
            ),
          ),
        if (steps.isEmpty)
          EmptyState(icon: LucideIcons.listChecks, title: tr('No steps yet'), body: tr('Add what you do, in order.'))
        else
          RowGroup(
            children: [
              for (final (i, s) in steps.indexed)
                ListRow(
                  leading: SizedBox(
                    width: 28,
                    child: Text('${i + 1}', style: context.t.number(18).copyWith(color: context.c.textFaint)),
                  ),
                  title: s.title,
                  detail: [
                    secText(s.durationSec),
                    if (s.optional || s.shortSec == 0)
                      tr('not in the short version')
                    else if (s.shortSec != null && s.shortSec != s.durationSec)
                      tr('{time} in the short version', {'time': secText(s.shortSec!)}),
                    if (s.habitId != null) tr('completes a habit'),
                  ].join('  ·  '),
                ),
            ],
          ),
        if (start != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.md),
            child: Text(tr('{a} to {b} today', {'a': hhmm(start), 'b': hhmm(end!)}), style: context.t.caption, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}

Future<void> startRoutine(BuildContext context, WidgetRef ref, String id, RunVersion v) async {
  final router = GoRouter.of(context);
  if (await ref.act('routine.start', {'id': id, 'version': v.name}, true) != null) await router.push('/player');
}

class _Step {
  _Step({this.id, String title = '', this.sec = 300, this.short, this.optional = false, this.timer = true, this.habitId})
    : title = TextEditingController(text: title);
  final String? id;
  final TextEditingController title;
  int sec;
  int? short;
  bool optional, timer;
  String? habitId;
  final key = UniqueKey();
}

class RoutineEditPage extends ConsumerStatefulWidget {
  const RoutineEditPage({super.key, this.id, this.template});
  final String? id, template;
  @override
  ConsumerState<RoutineEditPage> createState() => _RoutineEditPageState();
}

class _RoutineEditPageState extends ConsumerState<RoutineEditPage> {
  final title = TextEditingController();
  var kind = RoutineKind.custom, trigger = RoutineTrigger.manual, triggerMin = 540, days = <int>[], remind = false;
  final steps = <_Step>[];

  @override
  void initState() {
    super.initState();
    final r = ref.read(routinesProvider).value?.where((r) => r.id == widget.id).firstOrNull;
    final t = routineTemplates.where((t) => t.key == widget.template).firstOrNull;
    if (r != null) {
      title.text = r.title;
      kind = r.kind;
      trigger = r.trigger;
      triggerMin = r.triggerMin;
      days = [...r.days];
      remind = r.remind;
      for (final s in ref.read(stepsProvider).value?[r.id] ?? const <RoutineStep>[]) {
        steps.add(
          _Step(
            id: s.id,
            title: s.title,
            sec: s.durationSec,
            short: s.shortSec,
            optional: s.optional,
            timer: s.hasTimer,
            habitId: s.habitId,
          ),
        );
      }
    } else if (t != null) {
      title.text = trMsg(t.title);
      kind = t.kind;
      trigger = t.trigger;
      triggerMin = t.triggerMin;
      days = [...t.days];
      for (final s in t.steps) {
        steps.add(_Step(title: trMsg(s.title), sec: s.min * 60, short: s.short * 60, optional: s.optional));
      }
    } else {
      steps.add(_Step());
    }
  }

  @override
  void dispose() {
    title.dispose();
    for (final s in steps) {
      s.title.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    final router = GoRouter.of(context);
    final r = await ref.act('routine.save', {
      'id': ?widget.id,
      'data': {
        'title': title.text.trim(),
        'kind': kind.name,
        'trigger': trigger.name,
        'triggerMin': trigger == RoutineTrigger.manual ? 0 : triggerMin,
        'days': days,
        'remind': remind,
      },
      'steps': [
        for (final s in steps)
          if (s.title.text.trim().isNotEmpty)
            {
              'id': ?s.id,
              'title': s.title.text.trim(),
              'durationSec': s.sec,
              'shortSec': s.short,
              'optional': s.optional,
              'hasTimer': s.timer,
              'habitId': s.habitId,
            },
      ],
    });
    if (r == null) return;
    if (remind && mounted) await ensureNotifications(context, ref, why: tr('Apogee can tell you when this routine starts.'));
    router.pop();
  }

  @override
  Widget build(BuildContext context) {
    final total = steps.where((s) => s.title.text.trim().isNotEmpty).fold<int>(0, (a, s) => a + s.sec);
    final times = ref.watch(dayTimesProvider);
    final start = switch (trigger) {
      RoutineTrigger.clock => triggerMin,
      RoutineTrigger.afterWake => times.wake + triggerMin,
      RoutineTrigger.beforeBed => times.bed - total ~/ 60,
      RoutineTrigger.manual => null,
    };
    return AppPage(
      title: widget.id == null ? tr('New routine') : tr('Edit routine'),
      subtitle: start == null
          ? tr('{time} in total', {'time': secText(total)})
          : tr('{a} to {b}, {time} in total', {'a': hhmm(start), 'b': hhmm(start + total ~/ 60), 'time': secText(total)}),
      bottom: Anchor(
        'routine.save',
        child: AppButton(tr('Save'), expand: true, onTap: title.text.trim().isEmpty || total == 0 ? null : save),
      ),
      children: [
        AppField(controller: title, label: tr('Name'), hint: tr('Calm morning'), onChanged: (_) => setState(() {})),
        SectionHeader(tr('Starts')),
        SegmentedTabs<RoutineTrigger>(
          options: {
            RoutineTrigger.afterWake: tr('Waking'),
            RoutineTrigger.clock: tr('At a time'),
            RoutineTrigger.beforeBed: tr('Bedtime'),
            RoutineTrigger.manual: tr('By hand'),
          },
          value: trigger,
          onChanged: (v) => setState(() {
            trigger = v;
            triggerMin = v == RoutineTrigger.clock ? 540 : 0;
          }),
        ),
        const SizedBox(height: Space.sm),
        if (trigger == RoutineTrigger.clock)
          RowGroup(
            children: [
              ListRow(
                icon: LucideIcons.clock,
                title: hhmm(triggerMin),
                chevron: true,
                onTap: () async {
                  final v = await pickTime(context, title: tr('Start time'), initial: triggerMin);
                  if (v != null) setState(() => triggerMin = v);
                },
              ),
            ],
          ),
        if (trigger != RoutineTrigger.manual) ...[
          const SizedBox(height: Space.sm),
          WeekdayPicker(
            value: days.isEmpty ? const [1, 2, 3, 4, 5, 6, 7] : days,
            onChanged: (v) => setState(() => days = v.length == 7 ? [] : v),
          ),
          const SizedBox(height: Space.sm),
          SwitchRow(title: tr('Remind me when it starts'), value: remind, onChanged: (v) => setState(() => remind = v)),
        ],
        SectionHeader(tr('Steps')),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          proxyDecorator: (child, _, _) => Material(color: Colors.transparent, child: child),
          onReorderItem: (from, to) => setState(() => steps.insert(to, steps.removeAt(from))),
          children: [for (final (i, s) in steps.indexed) _stepCard(context, i, s)],
        ),
        AppButton(tr('Add step'), icon: LucideIcons.plus, kind: ButtonKind.tonal, onTap: () => setState(() => steps.add(_Step()))),
      ],
    );
  }

  Widget _stepCard(BuildContext context, int i, _Step s) => Padding(
    key: s.key,
    padding: const EdgeInsets.only(bottom: Space.sm),
    child: AppCard(
      padding: const EdgeInsetsDirectional.fromSTEB(Space.md, Space.sm, Space.xs, Space.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: s.title,
                  style: context.t.bodyStrong,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration.collapsed(
                    hintText: tr('Step {n}', {'n': i + 1}),
                    hintStyle: context.t.bodyStrong.copyWith(color: context.c.textFaint),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: Space.xs),
                Wrap(
                  spacing: Space.xs,
                  children: [
                    AppChip(
                      secText(s.sec),
                      icon: LucideIcons.hourglass,
                      onTap: () async {
                        final v = await pickDuration(context, value: s.sec ~/ 60, title: tr('How long?'), clearable: false);
                        if (v?.value != null) setState(() => s.sec = v!.value! * 60);
                      },
                    ),
                    AppChip(tr('Options'), icon: LucideIcons.slidersHorizontal, onTap: () => _options(context, s)),
                  ],
                ),
              ],
            ),
          ),
          AppIconButton(
            LucideIcons.x,
            size: 18,
            color: context.c.textFaint,
            label: tr('Remove step'),
            onTap: () => setState(() => steps.removeAt(i)),
          ),
          ReorderableDragStartListener(
            index: i,
            child: Semantics(
              label: tr('Move step'),
              child: SizedBox(width: 44, height: 44, child: Icon(LucideIcons.gripVertical, size: 20, color: context.c.textFaint)),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _options(BuildContext context, _Step s) => showAppSheet<void>(
    context,
    title: s.title.text.isEmpty ? tr('Step') : s.title.text,
    builder: (_) => StatefulBuilder(
      builder: (context, set) {
        void change(VoidCallback f) {
          set(f);
          setState(() {});
        }

        final habits = ref.read(habitsProvider).value ?? const <Habit>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchRow(
              title: tr('Part of the short version'),
              value: s.short != 0 && !s.optional,
              onChanged: (v) => change(() {
                s.short = v ? null : 0;
                if (v) s.optional = false;
              }),
            ),
            if (s.short != 0 && !s.optional)
              ListRow(
                title: tr('Time in the short version'),
                detail: secText(s.short ?? s.sec),
                chevron: true,
                onTap: () async {
                  final v = await pickDuration(
                    context,
                    value: (s.short ?? s.sec) ~/ 60,
                    title: tr('Time in the short version'),
                    clearable: false,
                  );
                  if (v?.value != null) change(() => s.short = v!.value! * 60);
                },
              ),
            SwitchRow(title: tr('Optional'), value: s.optional, onChanged: (v) => change(() => s.optional = v)),
            SwitchRow(title: tr('Show a timer'), value: s.timer, onChanged: (v) => change(() => s.timer = v)),
            ListRow(
              title: habits.where((h) => h.id == s.habitId).firstOrNull?.title ?? tr('Not linked to a habit'),
              detail: tr('Completes this habit'),
              chevron: true,
              onTap: () async {
                final v = await pickOne<String>(
                  context,
                  title: tr('Habit'),
                  value: s.habitId,
                  none: tr('Not linked to a habit'),
                  options: [for (final h in habits) (h.id, h.title, iconOf(h.icon), areaColor(context, h.color))],
                );
                if (v != null) change(() => s.habitId = v.value);
              },
            ),
          ],
        );
      },
    ),
  );
}
