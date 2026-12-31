import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/routines/player.dart';
import '../../domain/time/day.dart';
import '../../platform/device.dart';
import '../routines/player_page.dart' show clock, hhmmOf;
import '../tasks/pickers.dart';
import 'soundscape.dart';
import 'start.dart';

class FocusTab extends ConsumerWidget {
  const FocusTab({super.key, this.taskId, this.bookId});
  final String? taskId, bookId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(activeFocusProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: Motion.of(context, Motion.emphasized),
          child: !s.hasValue
              ? const SizedBox()
              : (s.value == null
                    ? FocusSetup(key: ValueKey('setup-$taskId-$bookId'), taskId: taskId, bookId: bookId)
                    : FocusRunning(s.value!, key: const ValueKey('run'))),
        ),
      ),
    );
  }
}

final focusTodayProvider = FutureProvider(
  (ref) => ref.listOf<FocusSession>(
    'focusSession',
    where: "logical_day = ? AND status = 'done'",
    args: [ref.watch(todayProvider)],
    order: 'started_at DESC',
  ),
);

class FocusSetup extends ConsumerStatefulWidget {
  const FocusSetup({super.key, this.taskId, this.bookId});
  final String? taskId, bookId;
  @override
  ConsumerState<FocusSetup> createState() => _FocusSetupState();
}

class _FocusSetupState extends ConsumerState<FocusSetup> {
  late String? task = widget.taskId, book = widget.bookId;
  String? project;
  late var minutes = ref.read(settingsProvider).integer('focusMin'), breakMin = _breakFor(minutes);
  var countUp = false;

  /// Until somebody chooses, the first open priority is suggested. A finished task never stays here.
  var chosen = false;
  static const presets = [(25, 5), (50, 10), (90, 20)];
  static int _breakFor(int m) => presets.where((x) => x.$1 == m).firstOrNull?.$2 ?? (m / 5).round().clamp(3, 30);
  final intention = TextEditingController();

  @override
  void dispose() {
    intention.dispose();
    super.dispose();
  }

  Future<void> choose() async {
    final app = ref.app, today = ref.read(todayProvider);
    final tasks = await app.store.list<Task>(
      where: "status IN ('todo','inbox')",
      order: "focus_day = '$today' DESC, scheduled_day = '$today' DESC, priority DESC, sort_order",
      limit: 40,
    );
    final books = (ref.read(booksProvider).value ?? const <Book>[]).where((b) => b.status == BookStatus.reading);
    final projects = (ref.read(projectsProvider).value ?? const <Project>[]).where((p) => p.status == ProjectStatus.active);
    if (!mounted) return;
    final v = await pickOne<(String, String)>(
      context,
      title: tr('Focus on'),
      none: tr('Nothing in particular'),
      options: [
        for (final t in tasks) (('task', t.id), t.title, LucideIcons.circle, null),
        for (final b in books) (('book', b.id), b.title, LucideIcons.bookOpen, context.c.area2),
        for (final p in projects) (('project', p.id), p.title, LucideIcons.folder, areaColor(context, p.color)),
      ],
    );
    if (v == null) return;
    setState(() {
      chosen = true;
      task = v.value?.$1 == 'task' ? v.value!.$2 : null;
      book = v.value?.$1 == 'book' ? v.value!.$2 : null;
      project = v.value?.$1 == 'project' ? v.value!.$2 : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    var t = task == null ? null : ref.watch(taskProvider(task!)).value;
    if (t?.status == TaskStatus.done || t?.status == TaskStatus.dropped) t = null;
    if (t == null && !chosen && book == null && project == null) {
      t = ref.watch(prioritiesProvider).value?.where((t) => t.status == TaskStatus.todo).firstOrNull;
    }
    final target = t;
    final b = ref.watch(booksProvider).value?.where((b) => b.id == book).firstOrNull;
    final p = ref.watch(projectMapProvider)[project];
    final done = ref.watch(focusTodayProvider).value ?? const <FocusSession>[];
    final custom = !countUp && !presets.any((x) => x.$1 == minutes);
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 120),
      children: [
        Text(tr('Focus'), style: context.t.title),
        const SizedBox(height: Space.lg),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: Space.xl, horizontal: Space.lg),
          child: Column(
            children: [
              ProgressRing(
                value: countUp ? 1 : minutes / 120,
                size: 164,
                stroke: 12,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (countUp)
                      Icon(LucideIcons.infinity, size: 44, color: context.c.primaryText)
                    else
                      AnimatedNumber(minutes, style: context.t.number(56)),
                    Text(countUp ? tr('stopwatch') : tr('minutes'), style: context.t.secondary),
                  ],
                ),
              ),
              const SizedBox(height: Space.xl),
              Anchor(
                'focus.length',
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: Space.sm,
                  runSpacing: Space.sm,
                  children: [
                    for (final (m, r) in presets)
                      AppChip(
                        '$m / $r',
                        selected: !countUp && minutes == m,
                        onTap: () => setState(() {
                          minutes = m;
                          breakMin = r;
                          countUp = false;
                        }),
                      ),
                    AppChip(
                      custom ? durationText(minutes) : tr('Custom'),
                      selected: custom,
                      onTap: () async {
                        final v = await pickDuration(context, value: minutes, title: tr('Focus for'), clearable: false);
                        if (v?.value != null) {
                          setState(() {
                            minutes = v!.value!.clamp(5, 240);
                            breakMin = _breakFor(minutes);
                            countUp = false;
                          });
                        }
                      },
                    ),
                    AppChip(tr('Stopwatch'), selected: countUp, onTap: () => setState(() => countUp = true)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        Anchor(
          'focus.task',
          child: RowGroup(
            children: [
              ListRow(
                icon: b != null ? LucideIcons.bookOpen : (p != null ? LucideIcons.folder : LucideIcons.target),
                title: t?.title ?? b?.title ?? p?.title ?? tr('Choose a task, book or project'),
                detail: t?.estimateMin == null ? null : tr('Estimated {time}', {'time': durationText(t!.estimateMin!)}),
                chevron: true,
                onTap: choose,
              ),
            ],
          ),
        ),
        if (target != null) ...[const SizedBox(height: Space.sm), HardStart(target)],
        const SizedBox(height: Space.md),
        AppField(
          controller: intention,
          label: tr('What will be finished at the end?'),
          hint: tr('First draft of page one'),
          action: TextInputAction.done,
        ),
        const SizedBox(height: Space.lg),
        Anchor(
          'focus.start',
          child: AppButton(
            tr('Start focus'),
            icon: LucideIcons.play,
            expand: true,
            onTap: () async {
              FocusScope.of(context).unfocus();
              if (target != null && !await mayBegin(context, ref.app, target)) return;
              final r = await ref.act('focus.start', {
                'taskId': ?target?.id,
                'bookId': ?book,
                'projectId': ?project,
                'plannedMin': minutes,
                'breakMin': breakMin,
                'countUp': countUp,
                'intention': intention.text.trim(),
              }, true);
              if (r == null) return;
              await startChosenSoundscape(ref);
              if (!countUp) await ref.set('focusMin', minutes);
            },
          ),
        ),
        const SizedBox(height: Space.lg),
        const RowGroup(children: [SoundscapeRow()]),
        if (done.isNotEmpty) ...[
          SectionHeader(tr('Today'), trailing: Text(durationText(done.fold<int>(0, (s, x) => s + x.focusedMin)), style: context.t.label)),
          RowGroup(children: [for (final x in done) _SessionRow(x)]),
        ],
      ],
    );
  }
}

class _SessionRow extends ConsumerWidget {
  const _SessionRow(this.s);
  final FocusSession s;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = s.taskId == null ? null : ref.watch(taskProvider(s.taskId!)).value;
    final (icon, color, label) = switch (s.outcome) {
      FocusOutcome.done => (LucideIcons.circleCheck, context.c.successText, tr('finished')),
      FocusOutcome.partly => (LucideIcons.circleDashed, context.c.warningText, tr('partly')),
      FocusOutcome.notDone => (LucideIcons.circle, context.c.textMuted, tr('not finished')),
      null => (LucideIcons.timer, context.c.textMuted, ''),
    };
    return ListRow(
      icon: icon,
      iconColor: color,
      title: t?.title ?? (s.intention.isEmpty ? tr('Focus') : s.intention),
      detail: [hhmm(ref.app.clock.minuteOf(s.startedAt)), durationText(s.focusedMin), if (label.isNotEmpty) label].join('  ·  '),
    );
  }
}

class FocusRunning extends ConsumerStatefulWidget {
  const FocusRunning(this.session, {super.key});
  final FocusSession session;
  @override
  ConsumerState<FocusRunning> createState() => _FocusRunningState();
}

class _FocusRunningState extends ConsumerState<FocusRunning> {
  late final Timer timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
    if (mounted) setState(() {});
  });
  var distractions = 0;
  var cued = false;

  @override
  void initState() {
    super.initState();
    timer.isActive;
    unawaited(Device.keepAwake(on: true, by: 'focus'));
  }

  @override
  void dispose() {
    timer.cancel();
    unawaited(Device.keepAwake(on: false, by: 'focus'));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session, c = context.c, app = ref.app, now = app.clock.now();
    final elapsed = FocusTimer.elapsedMs(s, now) ~/ 1000, left = FocusTimer.remainingSec(s, now);
    final over = FocusTimer.isOver(s, now), paused = s.pausedAt != null;
    if (over && !cued) {
      cued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Feedbacks.warn();
        Feedbacks.play(Sfx.soft);
        stopSoundscape();
      });
    }
    final t = s.taskId == null ? null : ref.watch(taskProvider(s.taskId!)).value;
    final book = ref.watch(booksProvider).value?.where((b) => b.id == s.bookId).firstOrNull;
    final name = t?.title ?? book?.title ?? ref.watch(projectMapProvider)[s.projectId]?.title;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 100),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight - 124),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (name != null)
                Text(name, style: context.t.headline, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis),
              if (s.intention.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Space.sm),
                  child: Text(s.intention, style: context.t.secondary, textAlign: TextAlign.center),
                ),
              const SizedBox(height: Space.xl),
              ProgressRing(
                value: s.countUp ? (elapsed % 3600) / 3600 : (over ? 1 : elapsed / (s.plannedMin * 60)),
                size: (box.maxHeight * 0.4).clamp(180, 280),
                stroke: 14,
                color: over ? c.success : c.primary,
                duration: const Duration(milliseconds: 520),
                label: s.countUp
                    ? tr('{n} minutes focused', {'n': elapsed ~/ 60})
                    : tr('{n} minutes left', {'n': (left / 60).ceil().clamp(0, 999)}),
                child: Padding(
                  padding: const EdgeInsets.all(Space.xl),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(over ? tr('Done') : clock(s.countUp ? elapsed : left), style: context.t.number(over ? 40 : 54)),
                        const SizedBox(height: 4),
                        Text(
                          over
                              ? tr('{time} focused', {'time': durationText(s.plannedMin)})
                              : (paused
                                    ? tr('paused')
                                    : (s.countUp
                                          ? tr('counting up')
                                          : tr('until {time}', {'time': hhmmOf(app.clock.minuteOf(FocusTimer.endsAt(s)))}))),
                          style: context.t.secondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Space.xl),
              if (over || s.countUp)
                AppButton(tr('Finish'), icon: LucideIcons.check, expand: true, onTap: () => finishFocus(context, ref, s, distractions))
              else
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        paused ? tr('Continue') : tr('Pause'),
                        icon: paused ? LucideIcons.play : LucideIcons.pause,
                        onTap: () => ref.act(paused ? 'focus.resume' : 'focus.pause', const {}, true),
                      ),
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Anchor(
                        'focus.finish',
                        child: AppButton(tr('Finish now'), kind: ButtonKind.tonal, onTap: () => finishFocus(context, ref, s, distractions)),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: Space.sm),
              if (!s.countUp)
                AppButton(
                  tr('5 more minutes'),
                  kind: ButtonKind.ghost,
                  onTap: () => ref.act('focus.extend', {'min': 5}, true).then((_) => cued = false),
                ),
              const SizedBox(height: Space.md),
              RowGroup(
                children: [
                  const SoundscapeRow(live: true),
                  ListRow(
                    icon: LucideIcons.zapOff,
                    title: tr('Distracted for a moment'),
                    detail: distractions == 0
                        ? tr('Tap to note it and move on')
                        : tr('{n, plural, one{noted once} other{noted # times}}', {'n': distractions}),
                    onTap: () {
                      Feedbacks.select();
                      setState(() => distractions++);
                    },
                  ),
                ],
              ),
              const SizedBox(height: Space.md),
              AppButton(
                tr('Cancel without saving'),
                kind: ButtonKind.ghost,
                onTap: () async {
                  if (elapsed > 120 &&
                      !await confirm(
                        context,
                        title: tr('Cancel this session?'),
                        body: tr('The {time} will not be counted.', {'time': durationText(elapsed ~/ 60)}),
                        action: tr('Cancel it'),
                      ))
                    return;
                  await stopSoundscape();
                  await act(app, 'focus.cancel', const {}, true);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> finishFocus(BuildContext context, WidgetRef ref, FocusSession s, int distractions) async {
  final app = ref.app;
  final book = ref.read(booksProvider).value?.where((b) => b.id == s.bookId).firstOrNull;
  final r = await showAppSheet<Map<String, Object?>>(
    context,
    title: s.intention.isEmpty ? tr('How did it go?') : s.intention,
    builder: (_) => _FinishForm(s, book: book, distractions: distractions),
  );
  if (r == null) return;
  await stopSoundscape();
  final res = await act(app, 'focus.finish', r);
  if (res != null && context.mounted && !s.countUp) toast(tr('A {n} minute break now helps the next session.', {'n': s.breakMin}));
}

class _FinishForm extends StatefulWidget {
  const _FinishForm(this.s, {this.book, required this.distractions});
  final FocusSession s;
  final Book? book;
  final int distractions;
  @override
  State<_FinishForm> createState() => _FinishFormState();
}

class _FinishFormState extends State<_FinishForm> {
  late var n = widget.distractions;
  late final position = TextEditingController(text: widget.book == null ? '' : '${widget.book!.position.round()}');
  @override
  void dispose() {
    position.dispose();
    super.dispose();
  }

  void go(FocusOutcome o) => Navigator.pop(context, <String, Object?>{
    'outcome': o.name,
    'distractions': n,
    if (o == FocusOutcome.done && widget.s.taskId != null) 'completeTask': true,
    if (widget.book != null) 'position': double.tryParse(position.text.replaceAll(',', '.')) ?? widget.book!.position,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.book != null) ...[
        AppField(
          controller: position,
          number: true,
          label: widget.book!.mode == BookMode.percent ? tr('Now at percent') : tr('Now on page'),
        ),
        const SizedBox(height: Space.lg),
      ],
      Row(
        children: [
          Expanded(child: Text(tr('Distractions'), style: context.t.body)),
          NumberStepper(value: n, min: 0, max: 99, label: tr('Distractions'), onChanged: (v) => setState(() => n = v.round())),
        ],
      ),
      const SizedBox(height: Space.lg),
      Anchor(
        'focus.done',
        child: AppButton(
          widget.s.taskId != null ? tr('Finished, complete the task') : tr('Finished'),
          icon: LucideIcons.check,
          onTap: () => go(FocusOutcome.done),
        ),
      ),
      const SizedBox(height: Space.sm),
      AppButton(tr('Partly'), kind: ButtonKind.tonal, onTap: () => go(FocusOutcome.partly)),
      const SizedBox(height: Space.sm),
      AppButton(tr('Not this time'), kind: ButtonKind.ghost, onTap: () => go(FocusOutcome.notDone)),
    ],
  );
}
