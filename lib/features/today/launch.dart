import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/sleep/sleep.dart';
import '../../domain/tasks/planner.dart';
import '../../domain/time/day.dart';
import '../routines/routine_pages.dart';
import 'ready.dart';
import 'today_tab.dart';

/// Instant of an offset from midnight of [day]. Negative offsets are the evening before.
int instantAt(LogicalClock c, String day, int offset) => offset < 0 ? c.at(Day.add(day, -1), offset + 1440) : c.at(day, offset);

/// Shared frame for the two short daily rituals.
class RitualPage extends StatelessWidget {
  const RitualPage({
    super.key,
    required this.step,
    required this.steps,
    required this.title,
    this.subtitle,
    required this.child,
    required this.actions,
    required this.onBack,
    this.trailing,
    this.close = true,
  });
  final Widget? trailing;

  /// False when there is nothing behind the first step.
  final bool close;
  final int step, steps;
  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: BottomActions(
      child: Row(
        children: [
          for (final (i, a) in actions.indexed) ...[
            if (i > 0) const SizedBox(width: Space.sm),
            Expanded(child: i == actions.length - 1 ? Anchor('ritual.next', child: a) : a),
          ],
        ],
      ),
    ),
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.lg, 0),
            child: Row(
              children: [
                if (step > 0 || close)
                  AppIconButton(
                    step == 0 ? LucideIcons.x : LucideIcons.arrowLeft,
                    label: step == 0 ? tr('Close') : tr('Back'),
                    onTap: onBack,
                  ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: ProgressLine(value: (step + 1) / steps, label: tr('Step {a} of {b}', {'a': step + 1, 'b': steps})),
                ),
                if (trailing != null) ...[const SizedBox(width: Space.sm), trailing!],
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: Motion.of(context, Motion.standard),
              switchInCurve: Motion.curveOut,
              switchOutCurve: Motion.curveIn,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: a.drive(Tween(begin: const Offset(0.06, 0), end: Offset.zero)),
                  child: child,
                ),
              ),
              child: ListView(
                key: ValueKey(step),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xl),
                children: [
                  Text(title, style: context.t.title),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: Space.sm),
                      child: Text(subtitle!, style: context.t.secondary),
                    ),
                  const SizedBox(height: Space.xl),
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class EnergyPicker extends StatelessWidget {
  const EnergyPicker({super.key, required this.value, required this.onChanged});
  final int? value;
  final ValueChanged<int> onChanged;
  static List<String> get names => [tr('Empty'), tr('Low'), tr('Okay'), tr('Good'), tr('Full')];
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 1; i <= 5; i++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Pressable(
              semanticLabel: tr('Energy {n} of 5, {name}', {'n': i, 'name': names[i - 1]}),
              excludeChildSemantics: true,
              selected: value == i,
              onTap: () {
                Feedbacks.select();
                onChanged(i);
              },
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: Motion.of(context, Motion.standard),
                    curve: Motion.curveOut,
                    height: 40.0 + i * 16,
                    decoration: BoxDecoration(
                      color: value != null && i <= value! ? context.c.primary : context.c.surface,
                      borderRadius: BorderRadius.circular(Radii.md),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$i',
                      style: context.t.number(20).copyWith(color: value != null && i <= value! ? context.c.onPrimary : context.c.textMuted),
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  Text(names[i - 1], style: context.t.caption.copyWith(color: value == i ? context.c.text : null), maxLines: 1),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

/// Two taps: correct the times if needed, then save.
class NightForm extends ConsumerStatefulWidget {
  const NightForm({super.key, required this.onChanged});
  final void Function(int bedAt, int wakeAt) onChanged;
  @override
  ConsumerState<NightForm> createState() => _NightFormState();
}

class _NightFormState extends ConsumerState<NightForm> {
  late int bed, wake;
  late final String today = ref.read(todayProvider);
  @override
  void initState() {
    super.initState();
    final c = ref.app.clock;
    final n = SleepEngine.nightFor(
      ref.read(sleepPlanProvider).value ?? const SleepPlan(id: 'x', freeDays: [6, 7]),
      today,
      ref.read(settingsProvider).age,
    );
    final now = c.nowMin;
    bed = n.bedMin;
    // Someone who opens the app before the planned time has clearly woken up.
    wake = now < n.wakeMin && now > 180 ? now : n.wakeMin;
    WidgetsBinding.instance.addPostFrameCallback((_) => _tell());
  }

  int get asleep => (wake - bed) % 1440;
  void _tell() {
    final c = ref.app.clock, wakeAt = c.at(today, wake);
    widget.onChanged(instantAt(c, today, wake - asleep), wakeAt);
  }

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData i, String label, int v, ValueChanged<int> set) => Expanded(
      child: AppCard(
        label: '$label ${hhmm(v)}',
        onTap: () async {
          final r = await pickTime(context, title: label, initial: v);
          if (r == null) return;
          setState(() => set(r));
          _tell();
        },
        child: Column(
          children: [
            Icon(i, color: context.c.calmText),
            const SizedBox(height: Space.sm),
            Text(hhmm(v), style: context.t.number(32)),
            const SizedBox(height: 2),
            Text(label, style: context.t.caption),
          ],
        ),
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            tile(LucideIcons.moon, tr('Fell asleep'), bed, (v) => bed = v),
            const SizedBox(width: Space.md),
            tile(LucideIcons.sun, tr('Woke up'), wake, (v) => wake = v),
          ],
        ),
        const SizedBox(height: Space.lg),
        Text(tr('{time} of sleep', {'time': durationText(asleep)}), style: context.t.section),
      ],
    );
  }
}

class LaunchPage extends ConsumerStatefulWidget {
  const LaunchPage({super.key});
  @override
  ConsumerState<LaunchPage> createState() => _LaunchPageState();
}

class _LaunchPageState extends ConsumerState<LaunchPage> {
  var step = 0;
  (int, int)? night;
  int? energy;
  late var ids = [
    for (final t in ref.read(prioritiesProvider).value ?? const <Task>[])
      if (t.status != TaskStatus.done) t.id,
  ];
  late String? frog = currentFrog(ref) ?? ids.firstOrNull;
  final first = TextEditingController(), cue = TextEditingController();
  Task? hard;
  PlanResult? plan;
  Map<String, String> titles = const {};

  SleepLog? get logged => ref.read(sleepLogsProvider).value?.where((l) => l.logicalDay == ref.read(todayProvider)).firstOrNull;

  @override
  void dispose() {
    first.dispose();
    cue.dispose();
    super.dispose();
  }

  /// A frog that was prepared in the evening needs no second question.
  Future<void> choose() async {
    final t = frog == null ? null : await ref.app.store.get<Task>(frog!);
    if (!mounted) return;
    if (t == null || t.cue != null) return afterPriorities();
    setState(() {
      if (hard?.id != t.id) first.text = '';
      hard = t;
      step = 3;
    });
  }

  Future<void> afterPriorities() async {
    final app = ref.app;
    if (await act(app, 'checkin.morning', {'energy': energy, 'priorities': ids, 'frog': frog}, true) == null) return;
    if (hard != null && (first.text.trim().isNotEmpty || cue.text.trim().isNotEmpty)) {
      if (await act(app, 'task.prepare', {'id': hard!.id, 'step': first.text.trim(), 'cue': cue.text.trim()}, true) == null) return;
    }
    if (!mounted) return;
    final today = ref.read(todayProvider);
    final p = await ref.read(viewsProvider).autoPlan(from: today, to: today);
    titles = {for (final t in await app.store.list<Task>(where: "status IN ('todo','inbox')")) t.id: t.title};
    if (!mounted) return;
    setState(() {
      plan = p;
      step = 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    final log = ref.watch(sleepLogsProvider).value?.where((l) => l.logicalDay == ref.watch(todayProvider)).firstOrNull;
    ref.watch(sleepPlanProvider);
    final today = ref.watch(todayProvider), c = ref.app.clock;
    void next() => setState(() => step++);
    final (title, subtitle, child, actions) = switch (step) {
      0 => (
        tr('How was the night?'),
        log != null ? tr('This night is already recorded.') : tr('Tap a time to correct it.'),
        log == null
            ? NightForm(onChanged: (b, w) => night = (b, w)) as Widget
            : AppCard(
                child: Text(
                  tr('{a} to {b}, {time} of sleep', {
                    'a': hhmm(c.minuteOf(log.bedAt)),
                    'b': hhmm(c.minuteOf(log.wakeAt)),
                    'time': durationText(log.asleepMin),
                  }),
                  style: context.t.section,
                ),
              ),
        [
          if (log == null) AppButton(tr('Skip'), kind: ButtonKind.tonal, onTap: next),
          AppButton(
            log == null ? tr('That is right') : tr('Next'),
            onTap: () async {
              if (log == null && night != null && await ref.act('sleep.log', {'bedAt': night!.$1, 'wakeAt': night!.$2}, true) == null)
                return;
              next();
            },
          ),
        ],
      ),
      1 => (
        tr('How much energy do you have?'),
        tr('Honest is better than high.'),
        Anchor(
          'launch.energy',
          child: EnergyPicker(value: energy, onChanged: (v) => setState(() => energy = v)),
        ),
        [AppButton(tr('Next'), onTap: energy == null ? null : next)],
      ),
      2 => (
        tr('What matters today?'),
        (energy ?? 3) <= 2
            ? tr('With low energy, one priority is plenty.')
            : tr('Up to three. The one that matters most is your frog: it goes first.'),
        Anchor(
          'launch.list',
          child: PriorityList(
            ids: ids,
            limit: 10,
            frog: frog,
            onFrog: (v) => setState(() => frog = v),
            onChanged: (v) => setState(() {
              ids = v;
              frog = nextFrog(v, frog);
            }),
          ),
        ),
        [AppButton(ids.isEmpty ? tr('Continue without') : tr('Next'), onTap: choose)],
      ),
      3 => (
        tr('How will you start?'),
        tr('A first action and a moment make it easy to begin. Both are optional.'),
        ReadyForm(title: hard!.title, step: first, cue: cue),
        [AppButton(tr('Next'), onTap: afterPriorities)],
      ),
      _ => (
        tr('Your day'),
        plan!.placed.isEmpty ? tr('Everything important already has its place.') : tr('A suggestion. You can move everything later.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (plan!.placed.isNotEmpty)
              RowGroup(
                children: [
                  for (final p in plan!.placed)
                    ListRow(
                      icon: LucideIcons.clock,
                      title: titles[p.taskId] ?? '',
                      detail: '${span(p.start, p.end)}  ·  ${trMsg(p.reason)}',
                    ),
                ],
              ),
            if (plan!.unplaced.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: Space.lg),
                child: Text(
                  tr(
                    '{n, plural, one{# task does not fit today and stays without a time.} other{# tasks do not fit today and stay without a time.}}',
                    {'n': plan!.unplaced.length},
                  ),
                  style: context.t.secondary,
                ),
              ),
          ],
        ),
        [
          if (plan!.placed.isNotEmpty) AppButton(tr('Without times'), kind: ButtonKind.tonal, onTap: () => context.pop()),
          AppButton(
            plan!.placed.isEmpty ? tr('Start the day') : tr('Use this plan'),
            onTap: () async {
              final router = GoRouter.of(context);
              if (plan!.placed.isNotEmpty)
                await ref.act('plan.apply', {
                  'placements': [for (final p in plan!.placed) p.toJson()],
                }, true);
              Feedbacks.celebrate();
              router.pop();
            },
          ),
        ],
      ),
    };
    return RitualPage(
      step: step,
      steps: 5,
      title: title,
      subtitle: subtitle,
      onBack: () => step == 0 ? context.pop() : setState(() => step -= step == 4 && hard == null ? 2 : 1),
      actions: actions,
      child: KeyedSubtree(key: ValueKey('$today-$step'), child: child),
    );
  }
}

final _doneProvider = FutureProvider.autoDispose(
  (ref) =>
      ref.listOf<Task>('task', where: "completed_day = ? AND status = 'done'", args: [ref.watch(todayProvider)], order: 'completed_at'),
);
final _leftProvider = FutureProvider.autoDispose((ref) {
  final d = ref.watch(todayProvider);
  return ref.listOf<Task>(
    'task',
    where: "status = 'todo' AND (scheduled_day <= ? OR focus_day <= ?)",
    args: [d, d],
    order: 'priority DESC, sort_order',
  );
});
final _focusMinProvider = FutureProvider.autoDispose(
  (ref) async => (await ref.listOf<FocusSession>(
    'focusSession',
    where: "logical_day = ? AND status = 'done'",
    args: [ref.watch(todayProvider)],
  )).fold<int>(0, (s, f) => s + f.focusedMin),
);

class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});
  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage> {
  var step = 0;
  final note = TextEditingController(), action = TextEditingController(), cue = TextEditingController();
  String? first;
  Task? frog;
  @override
  void dispose() {
    note.dispose();
    action.dispose();
    cue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider), tomorrow = Day.add(today, 1);
    final done = ref.watch(_doneProvider).value ?? const <Task>[], left = ref.watch(_leftProvider).value ?? const <Task>[];
    final focus = ref.watch(_focusMinProvider).value ?? 0;
    final logs = ref.watch(habitLogsProvider).value;
    final kept = (ref.watch(habitsProvider).value ?? const <Habit>[]).where((h) {
      final l = logs?[h.id]?[today]?.level;
      return l == LogLevel.normal || l == LogLevel.minimum;
    }).toList();
    final evening = ref.watch(routinesProvider).value?.where((r) => r.kind == RoutineKind.evening && r.enabled).firstOrNull;
    final bed = ref.watch(dayTimesProvider).bed;
    void next() => setState(() => step++);
    Future<void> land() async {
      final router = GoRouter.of(context), app = ref.app, name = frog?.title;
      if (await act(app, 'checkin.evening', {
            if (note.text.trim().isNotEmpty) 'note': note.text.trim(),
            'nextTaskId': ?first,
            if (first != null && action.text.trim().isNotEmpty) 'step': action.text.trim(),
            if (first != null && cue.text.trim().isNotEmpty) 'cue': cue.text.trim(),
          }, true) ==
          null)
        return;
      Feedbacks.celebrate();
      router.pop();
      if (evening != null && await act(app, 'routine.start', {'id': evening.id, 'version': 'full'}, true) != null) {
        await router.push('/player');
      } else {
        toast(
          name == null
              ? tr('Day landed. Lights down by {time}.', {'time': hhmm(bed)})
              : tr('Day landed. "{title}" is ready for tomorrow, so you can let it go.', {'title': name}),
        );
      }
    }

    final landText = evening != null ? tr('Start {title}', {'title': evening.title}) : tr('Land the day');
    final (title, subtitle, child, actions) = switch (step) {
      0 => (
        tr('What got done'),
        done.isEmpty && kept.isEmpty && focus == 0 ? tr('A quiet day. That happens, and tomorrow is a fresh start.') : null,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: StatTile(label: tr('Tasks'), value: done.length, icon: LucideIcons.check),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: StatTile(label: tr('Habits'), value: kept.length, icon: LucideIcons.sprout),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: StatTile(label: tr('Focus min'), value: focus, icon: LucideIcons.timer),
                ),
              ],
            ),
            const SizedBox(height: Space.lg),
            if (done.isNotEmpty || kept.isNotEmpty)
              RowGroup(
                children: [
                  for (final t in done) ListRow(icon: LucideIcons.check, iconColor: context.c.successText, title: t.title),
                  for (final h in kept) ListRow(icon: iconOf(h.icon), iconColor: areaColor(context, h.color), title: h.title),
                ],
              ),
          ],
        ) as Widget,
        [AppButton(tr('Next'), onTap: next)],
      ),
      1 => (
        left.isEmpty ? tr('Nothing left open') : tr('What about the rest?'),
        left.isEmpty ? tr('Everything planned for today has found its place.') : tr('Moving a task is a decision, not a failure.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Anchor(
              'landing.left',
              child: AnimatedItems<Task>(
                items: left,
                idOf: (t) => t.id,
                builder: (_, t, _) => Padding(
                  padding: const EdgeInsets.only(bottom: Space.md),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.title, style: context.t.bodyStrong),
                        const SizedBox(height: Space.sm),
                        Wrap(
                          spacing: Space.xs,
                          runSpacing: Space.xs,
                          children: [
                            AppChip(tr('Tomorrow'), onTap: () => ref.act('task.schedule', {'id': t.id, 'day': tomorrow}, true)),
                            AppChip(tr('Someday'), onTap: () => ref.act('task.status', {'id': t.id, 'status': 'someday'}, true)),
                            AppChip(tr('Done already'), onTap: () => ref.act('task.complete', {'id': t.id})),
                            AppChip(tr('Let it go'), onTap: () => ref.act('task.drop', {'id': t.id}, true)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        [
          if (left.length > 1)
            AppButton(
              tr('All to tomorrow'),
              kind: ButtonKind.tonal,
              onTap: () => ref.act('task.schedule', {
                'ids': [for (final t in left) t.id],
                'day': tomorrow,
              }, true),
            ),
          AppButton(left.isEmpty ? tr('Next') : tr('Leave as it is'), onTap: next),
        ],
      ),
      2 => (
        tr('One line about today'),
        tr('What will you remember? Only you can read it.'),
        AppField(controller: note, hint: tr('Good talk with a friend. Work was slow.'), maxLines: 5, minLines: 3),
        [AppButton(tr('Next'), onTap: next)],
      ),
      3 => (
        tr('What is tomorrow\'s frog?'),
        tr('The one task that matters most. You do it first, then the day is already a good one.'),
        Anchor(
          'landing.first',
          child: PriorityList(ids: [?first], limit: 8, onChanged: (v) => setState(() => first = v.isEmpty ? null : v.last)),
        ),
        [
          AppButton(
            first == null ? landText : tr('Next'),
            onTap: first == null
                ? land
                : () async {
                    final t = await ref.app.store.get<Task>(first!);
                    if (t == null || !mounted) return;
                    setState(() {
                      if (frog?.id != t.id) {
                        action.text = '';
                        cue.text = t.cue ?? '';
                      }
                      frog = t;
                      step = 4;
                    });
                  },
          ),
        ],
      ),
      _ => (
        tr('How will you start?'),
        tr('Decide it now and your head can stop working on it. Both are optional.'),
        ReadyForm(title: frog!.title, step: action, cue: cue),
        [AppButton(landText, onTap: land)],
      ),
    };
    return RitualPage(
      step: step,
      steps: first == null ? 4 : 5,
      title: title,
      subtitle: subtitle,
      onBack: () => step == 0 ? context.pop() : setState(() => step--),
      actions: actions,
      child: child,
    );
  }
}
