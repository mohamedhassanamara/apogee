import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/read/now.dart';
import '../../domain/entities/entities.dart';
import '../../domain/routines/player.dart';
import '../../domain/time/day.dart';
import '../../platform/device.dart';
import '../routines/player_page.dart' show clock, hhmmOf;
import '../tasks/pickers.dart';
import '../tasks/stuck.dart';
import 'soundscape.dart';

/// "Just 5 minutes": the smallest honest start.
const smallStart = 5;

int sessionLength(WidgetRef ref, Task? t) => (t?.estimateMin ?? ref.read(settingsProvider).integer('focusMin')).clamp(5, 180);

/// One tap from anywhere to a running session. What is already running is opened instead.
Future<void> startSession(BuildContext context, WidgetRef ref, {Task? task, String? bookId, int? min}) async {
  final app = ref.app, router = GoRouter.of(context);
  if (ref.read(activeFocusProvider).value == null) {
    final length = min ?? sessionLength(ref, task);
    final r = await act(app, 'focus.start', {
      'taskId': ?task?.id,
      'bookId': ?bookId,
      'plannedMin': length,
      'breakMin': (length / 5).round().clamp(5, 20),
    }, true);
    if (r == null) return;
    await startChosenSoundscape(ref);
  }
  if (router.state.uri.path != '/focus') await router.push<void>('/focus');
}

/// Full screen: the task, the time, and nothing else. After it, what comes next.
class SessionPage extends ConsumerStatefulWidget {
  const SessionPage({super.key, this.taskId, this.bookId});
  final String? taskId, bookId;
  @override
  ConsumerState<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends ConsumerState<SessionPage> {
  /// The session that just ended here, with its result.
  (FocusSession, FocusOutcome)? ended;
  DateTime? breakUntil;

  void leave() => context.canPop() ? context.pop() : context.go('/today');

  Future<void> finish(FocusSession s, FocusOutcome o) async {
    double? position;
    final book = ref.read(booksProvider).value?.where((b) => b.id == s.bookId).firstOrNull;
    if (book != null) {
      position = await _askPosition(context, book);
      if (position == null || !mounted) return;
    }
    await stopSoundscape();
    final r = await ref.act('focus.finish', {
      'outcome': o.name,
      if (o == FocusOutcome.done && s.taskId != null) 'completeTask': true,
      'position': ?position,
    }, true);
    if (r != null && mounted) setState(() => ended = (s, o));
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(activeFocusProvider);
    final Widget body;
    if (!s.hasValue) {
      body = const SizedBox();
    } else if (s.value != null) {
      ended = null;
      breakUntil = null;
      body = _Running(s.value!, key: ValueKey(s.value!.id), onFinish: finish, onLeave: leave);
    } else if (breakUntil != null) {
      body = _Break(breakUntil!, key: const ValueKey('break'), onDone: () => setState(() => breakUntil = null));
    } else if (ended != null) {
      body = _After(
        ended!.$1,
        ended!.$2,
        key: const ValueKey('after'),
        onLeave: leave,
        onBreak: () => setState(() => breakUntil = DateTime.now().add(Duration(minutes: ended!.$1.breakMin))),
      );
    } else {
      body = _Setup(key: const ValueKey('setup'), taskId: widget.taskId, bookId: widget.bookId, onLeave: leave);
    }
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(duration: Motion.of(context, Motion.emphasized), child: body),
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child, this.leading, this.trailing, required this.actions});
  final Widget child;
  final Widget? leading, trailing;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final head = Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
      child: Row(children: [?leading, const Spacer(), ?trailing]),
    );
    final buttons = Padding(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, a) in actions.indexed) ...[if (i > 0) const SizedBox(height: Space.sm), a],
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, space) {
        // The buttons stay at the bottom, unless large text on little space would leave no room for the timer.
        if (space.maxHeight < MediaQuery.textScalerOf(context).scale(400)) {
          return SingleChildScrollView(
            child: Column(
              children: [
                head,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.xl),
                  child: child,
                ),
                buttons,
              ],
            ),
          );
        }
        return Column(
          children: [
            head,
            Expanded(
              child: LayoutBuilder(
                builder: (_, box) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: Space.xl),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Center(child: child),
                  ),
                ),
              ),
            ),
            buttons,
          ],
        );
      },
    );
  }
}

class _Running extends ConsumerStatefulWidget {
  const _Running(this.session, {super.key, required this.onFinish, required this.onLeave});
  final FocusSession session;
  final Future<void> Function(FocusSession, FocusOutcome) onFinish;
  final VoidCallback onLeave;
  @override
  ConsumerState<_Running> createState() => _RunningState();
}

class _RunningState extends ConsumerState<_Running> {
  late final Timer timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
    if (mounted) setState(() {});
  });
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

  Future<void> cancel(int elapsed) async {
    final app = ref.app, leave = widget.onLeave;
    await stopSoundscape();
    if (await act(app, 'focus.cancel', const {}, true) == null) return;
    leave();
  }

  void more(int elapsed) => showAppSheet<void>(
    context,
    title: tr('This session'),
    builder: (sheet) => RowGroup(
      children: [
        const SoundscapeRow(live: true),
        if (!widget.session.countUp)
          ListRow(
            icon: LucideIcons.clockPlus,
            title: tr('Add 10 minutes'),
            onTap: () {
              Navigator.pop(sheet);
              ref.act('focus.extend', {'min': 10}, true).then((_) => cued = false);
            },
          ),
        ListRow(
          icon: LucideIcons.x,
          title: tr('Cancel this session'),
          detail: elapsed < 60 ? null : tr('The {time} will not be counted.', {'time': durationText(elapsed ~/ 60)}),
          onTap: () {
            Navigator.pop(sheet);
            cancel(elapsed);
          },
        ),
      ],
    ),
  );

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
    final name = t?.title ?? book?.title ?? ref.watch(projectMapProvider)[s.projectId]?.title ?? s.intention;
    final step = t == null ? null : ref.watch(subtasksProvider(t.id)).value?.where((x) => !x.done).firstOrNull;
    final small = !s.countUp && s.plannedMin <= smallStart;
    return _Frame(
      leading: AppIconButton(LucideIcons.chevronDown, label: tr('Back, the session keeps running'), onTap: widget.onLeave),
      trailing: AppIconButton(LucideIcons.ellipsis, label: tr('More'), onTap: () => more(elapsed)),
      actions: [
        if (over && small) ...[
          AppButton(
            tr('Keep going'),
            icon: LucideIcons.play,
            onTap: () => ref.act('focus.extend', {'min': 20}, true).then((_) => cued = false),
          ),
          AppButton(
            tr('The task is finished'),
            icon: LucideIcons.check,
            kind: ButtonKind.tonal,
            onTap: () => widget.onFinish(s, FocusOutcome.done),
          ),
          Anchor(
            'session.stop',
            child: AppButton(tr('Stop here, that counts'), kind: ButtonKind.ghost, onTap: () => widget.onFinish(s, FocusOutcome.partly)),
          ),
        ] else ...[
          Anchor(
            'session.done',
            child: AppButton(
              t == null ? tr('Finish') : tr('The task is finished'),
              icon: LucideIcons.check,
              expand: true,
              onTap: () => widget.onFinish(s, FocusOutcome.done),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: over
                    ? AppButton(
                        tr('10 more minutes'),
                        kind: ButtonKind.tonal,
                        onTap: () => ref.act('focus.extend', {'min': 10}, true).then((_) => cued = false),
                      )
                    : AppButton(
                        paused ? tr('Continue') : tr('Pause'),
                        icon: paused ? LucideIcons.play : LucideIcons.pause,
                        kind: ButtonKind.tonal,
                        onTap: () => ref.act(paused ? 'focus.resume' : 'focus.pause', const {}, true),
                      ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Anchor(
                  'session.stop',
                  child: AppButton(tr('Stop for now'), kind: ButtonKind.tonal, onTap: () => widget.onFinish(s, FocusOutcome.partly)),
                ),
              ),
            ],
          ),
          if (t != null)
            Anchor(
              'session.stuck',
              child: AppButton(tr('I\'m stuck'), kind: ButtonKind.ghost, expand: true, onTap: () => showStuck(context, ref, t)),
            ),
        ],
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (name.isNotEmpty)
            Text(name, style: context.t.headline, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis),
          if (step != null)
            Padding(
              padding: const EdgeInsets.only(top: Space.sm),
              child: Text(
                tr('First: {step}', {'step': step.title}),
                style: context.t.secondary,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          const SizedBox(height: Space.xl),
          ProgressRing(
            // Full at the start and empty at the end, like a kitchen timer.
            value: s.countUp ? (elapsed % 3600) / 3600 : (over ? 1 : 1 - elapsed / (s.plannedMin * 60)),
            size: (MediaQuery.sizeOf(context).height * 0.3).clamp(170, 270),
            stroke: 14,
            color: over ? c.success : c.primary,
            duration: const Duration(milliseconds: 520),
            label: s.countUp
                ? tr('{n} minutes so far', {'n': elapsed ~/ 60})
                : tr('{n} minutes left', {'n': (left / 60).ceil().clamp(0, 999)}),
            // Large text shrinks to the ring instead of leaving it.
            child: Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(over ? tr('Time') : clock(s.countUp ? elapsed : left), style: context.t.number(over ? 40 : 54)),
                    const SizedBox(height: 4),
                    Text(
                      over
                          ? tr('{time} done', {'time': durationText(s.plannedMin)})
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
          if (over && small)
            Padding(
              padding: const EdgeInsets.only(top: Space.xl),
              child: Text(tr('You started. That was the hard part.'), style: context.t.section, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}

/// Never a dead end: the next chosen task, a break, or the way back.
class _After extends ConsumerWidget {
  const _After(this.s, this.outcome, {super.key, required this.onLeave, required this.onBreak});
  final FocusSession s;
  final FocusOutcome outcome;
  final VoidCallback onLeave, onBreak;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = outcome == FocusOutcome.done, now = ref.watch(nowItemProvider);
    final t = s.taskId == null ? null : ref.watch(taskProvider(s.taskId!)).value;
    final next = now?.kind == NowKind.task && now!.task!.id != s.taskId ? now.task : null;
    final all = now?.kind == NowKind.done;
    return _Frame(
      leading: AppIconButton(LucideIcons.x, label: tr('Close'), onTap: onLeave),
      actions: [
        if (next != null) ...[
          AppButton(
            tr('Start the next one'),
            icon: LucideIcons.play,
            onTap: () => startSession(context, ref, task: next),
          ),
          AppButton(tr('Take a {n} minute break', {'n': s.breakMin}), icon: LucideIcons.coffee, kind: ButtonKind.tonal, onTap: onBreak),
          AppButton(tr('Back to Today'), kind: ButtonKind.ghost, onTap: onLeave),
        ] else
          Anchor('session.back', child: AppButton(tr('Back to Today'), expand: true, onTap: onLeave)),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? LucideIcons.circleCheckBig : LucideIcons.circleDashed,
            size: 56,
            color: done ? context.c.successText : context.c.calmText,
          ),
          const SizedBox(height: Space.lg),
          Text(
            done ? (all ? tr('Everything you chose is done') : tr('Finished')) : tr('Good. You moved it forward.'),
            style: context.t.title,
            textAlign: TextAlign.center,
          ),
          if (t != null)
            Padding(
              padding: const EdgeInsets.only(top: Space.sm),
              child: Text(t.title, style: context.t.secondary, textAlign: TextAlign.center),
            ),
          if (next != null) ...[
            const SizedBox(height: Space.xxl),
            Text(tr('Next'), style: context.t.label.copyWith(color: context.c.primaryText)),
            const SizedBox(height: Space.xs),
            Text(next.title, style: context.t.headline, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}

class _Break extends ConsumerStatefulWidget {
  const _Break(this.until, {super.key, required this.onDone});
  final DateTime until;
  final VoidCallback onDone;
  @override
  ConsumerState<_Break> createState() => _BreakState();
}

class _BreakState extends ConsumerState<_Break> {
  late final Timer timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
    if (mounted) setState(() {});
  });
  @override
  void initState() {
    super.initState();
    timer.isActive;
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.until.difference(DateTime.now()).inSeconds, over = left <= 0;
    return _Frame(
      actions: [AppButton(over ? tr('Continue') : tr('End the break'), onTap: widget.onDone)],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.coffee, size: 48, color: context.c.calmText),
          const SizedBox(height: Space.lg),
          Text(over ? tr('Break is over') : clock(left), style: over ? context.t.title : context.t.number(54)),
          const SizedBox(height: Space.sm),
          Text(tr('Stand up, drink something, look far away.'), style: context.t.secondary, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// Only for people who come here without a task, for example from the widget.
class _Setup extends ConsumerStatefulWidget {
  const _Setup({super.key, this.taskId, this.bookId, required this.onLeave});
  final String? taskId, bookId;
  final VoidCallback onLeave;
  @override
  ConsumerState<_Setup> createState() => _SetupState();
}

class _SetupState extends ConsumerState<_Setup> {
  late String? task = widget.taskId ?? ref.read(nowItemProvider)?.task?.id, book = widget.bookId;
  int? minutes;

  Future<void> choose() async {
    final app = ref.app, today = ref.read(todayProvider);
    final tasks = await app.store.list<Task>(
      where: "status IN ('todo','inbox')",
      order: "focus_day = '$today' DESC, scheduled_day = '$today' DESC, priority DESC, sort_order",
      limit: 40,
    );
    if (!mounted) return;
    final v = await pickOne<String>(
      context,
      title: tr('What will you work on?'),
      none: tr('Nothing in particular'),
      options: [for (final t in tasks) (t.id, t.title, LucideIcons.circle, null)],
    );
    if (v != null) {
      setState(() {
        task = v.value;
        book = null;
        minutes = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = task == null ? null : ref.watch(taskProvider(task!)).value;
    final b = ref.watch(booksProvider).value?.where((b) => b.id == book).firstOrNull;
    final m = minutes ?? sessionLength(ref, t);
    return _Frame(
      leading: AppIconButton(LucideIcons.x, label: tr('Close'), onTap: widget.onLeave),
      actions: [
        AppButton(
          tr('Start'),
          icon: LucideIcons.play,
          onTap: () => startSession(context, ref, task: t, bookId: book, min: m),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(b?.title ?? t?.title ?? tr('One thing at a time'), style: context.t.headline, textAlign: TextAlign.center),
          const SizedBox(height: Space.sm),
          if (b == null) AppButton(t == null ? tr('Choose a task') : tr('Choose another task'), kind: ButtonKind.ghost, onTap: choose),
          const SizedBox(height: Space.xl),
          Text(durationText(m), style: context.t.number(54)),
          const SizedBox(height: Space.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final d in const [5, 15, 25, 50]) AppChip(durationText(d), selected: m == d, onTap: () => setState(() => minutes = d)),
              AppChip(
                tr('Other'),
                onTap: () async {
                  final v = await pickDuration(context, value: m, title: tr('How long?'), clearable: false);
                  if (v?.value != null) setState(() => minutes = v!.value!.clamp(5, 240));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<double?> _askPosition(BuildContext context, Book book) {
  final c = TextEditingController(text: '${book.position.round()}');
  return showAppSheet<double>(
    context,
    title: book.title,
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppField(
          controller: c,
          number: true,
          autofocus: true,
          label: book.mode == BookMode.percent ? tr('Now at percent') : tr('Now on page'),
        ),
        const SizedBox(height: Space.lg),
        AppButton(tr('Save'), onTap: () => Navigator.pop(sheet, double.tryParse(c.text.replaceAll(',', '.')) ?? book.position)),
      ],
    ),
  );
}
