import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../data/commands/task_commands.dart' show maxPriorities;
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/read/now.dart';
import '../../data/read/soon.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../session/session_page.dart';
import '../tasks/capture.dart';
import '../tasks/stuck.dart';
import '../tasks/task_row.dart';
import 'setup_card.dart';

/// Answers one question: what should I do now? Never more than five things before scrolling:
/// the header, the card, the other chosen tasks, one small line, and the way out when it is too much.
class TodayTab extends ConsumerWidget {
  const TodayTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowItemProvider);
    final chosen = ref.watch(chosenProvider) ?? const <Task>[], soon = ref.watch(soonProvider), step = ref.watch(firstStepProvider);
    final working = now?.kind == NowKind.task || now?.kind == NowKind.done;
    final others = !working || now!.alone
        ? const <Task>[]
        : [
            ...orderChosen(chosen, ref.watch(todayProvider), ref.watch(minuteProvider)).where((t) => t.id != now.task?.id),
            ...chosen.where((t) => t.status == TaskStatus.done),
          ];
    final quiet = now == null || now.alone;
    // Something with a time wins over a set-up step. Only one of them is ever shown.
    final timed = soon.isNotEmpty && soon.first.at != null;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 120),
          children: [
            const _Header(),
            const SizedBox(height: Space.lg),
            const NowCard(),
            if (others.isNotEmpty) ...[
              SectionHeader(others.every((t) => t.status == TaskStatus.done) ? tr('Finished today') : tr('The rest of your 3')),
              Anchor('today.others', child: TaskGroup(others)),
            ],
            if (!quiet && step != null && !timed) ...[
              const SizedBox(height: Space.lg),
              SetupCard(step),
            ] else if (!quiet && soon.isNotEmpty) ...[
              const SizedBox(height: Space.lg),
              SoonLine(soon),
            ],
            const SizedBox(height: Space.lg),
            if (now?.alone ?? false)
              AppButton(tr('Bring everything back'), kind: ButtonKind.ghost, onTap: () => ref.act('calm.end', const {}, true))
            else if (working || now?.kind == NowKind.choose)
              Anchor(
                'today.overwhelmed',
                child: AppButton(tr('I\'m overwhelmed'), kind: ButtonKind.ghost, onTap: () => context.push('/overwhelmed')),
              ),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(stationProvider).value?.streak.current;
    final easy = ref.watch(summaryProvider).value?.lowPower ?? false;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(tr('Today'), style: context.t.title)),
              Text([dayLong(ref.watch(todayProvider)), if (easy) tr('Easy day')].join('  ·  '), style: context.t.secondary),
            ],
          ),
        ),
        if (streak != null && streak > 0)
          AppChip(
            tr('{n, plural, one{# day} other{# days}}', {'n': streak}),
            icon: LucideIcons.flame,
            selected: true,
            semanticLabel: tr('{n, plural, =0{No streak yet} one{# day streak} other{# day streak}}', {'n': streak}),
            onTap: () => context.go('/progress'),
          ),
        const ProfileButton(),
      ],
    );
  }
}

/// The same small door on every tab: settings, tools and learning.
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});
  @override
  Widget build(BuildContext context) => Anchor(
    'shell.profile',
    child: AppIconButton(
      LucideIcons.circleUserRound,
      size: 26,
      color: context.c.textMuted,
      label: tr('Profile: settings, tools and learn'),
      onTap: () => context.push('/me'),
    ),
  );
}

class NowCard extends ConsumerWidget {
  const NowCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(nowItemProvider);
    if (n == null) return const Skeleton(height: 230);
    final c = context.c, app = ref.app, t = n.task, minute = ref.watch(minuteProvider);
    final chosen = ref.watch(chosenProvider) ?? const <Task>[];
    AppButton main(String l, VoidCallback f, [IconData? i]) => AppButton(l, icon: i, expand: true, onTap: f);
    AppButton second(String l, VoidCallback f, [ButtonKind k = ButtonKind.tonal]) =>
        AppButton(l, kind: k, compact: true, tight: true, onTap: f);
    void close() => context.push('/close');

    final (String label, String title, String detail, Widget? button, List<Widget> small) = switch (n.kind) {
      NowKind.focus => (
        tr('In session'),
        _focusTitle(ref, n.focus!),
        n.focus!.pausedAt != null ? tr('Paused') : '',
        main(tr('Back to the session'), () => context.push('/focus'), LucideIcons.timer),
        const [],
      ),
      NowKind.run => (
        tr('Routine is running'),
        ref.watch(routinesProvider).value?.where((r) => r.id == n.run!.routineId).firstOrNull?.title ?? tr('Routine'),
        tr('Step {n}', {'n': n.run!.stepIndex + 1}),
        main(tr('Continue'), () => context.push('/player'), LucideIcons.play),
        const [],
      ),
      NowKind.capture => (
        tr('Start here'),
        tr('What is one thing you want to get done?'),
        tr('Write it down. Small is good.'),
        main(tr('Write it down'), () => showCapture(context, today: true), LucideIcons.pencil),
        const [],
      ),
      NowKind.choose => (
        tr('Your day'),
        tr('Choose your 3'),
        chosen.isEmpty
            ? tr('Pick up to 3 things that matter today. The rest can wait.')
            : tr('You wanted to start with "{title}".', {'title': chosen.first.title}),
        main(tr('Choose'), () => context.push('/choose')),
        const [],
      ),
      NowKind.task => (
        n.alone ? tr('Only this') : tr('Do this now'),
        t!.title,
        _about(ref, n),
        Anchor('today.start', child: main(tr('Start'), () => startSession(context, ref, task: t), LucideIcons.play)),
        [
          Anchor(
            'today.five',
            child: second(tr('Just 5 minutes'), () => startSession(context, ref, task: t, min: smallStart)),
          ),
          Anchor('today.stuck', child: second(tr('I\'m stuck'), () => showStuck(context, ref, t))),
        ],
      ),
      NowKind.done => (
        tr('Well done'),
        tr('Everything you chose is finished'),
        tr('The rest of the day is yours.'),
        // One thing in the morning is a start, not the end of the day.
        minute >= 16 * 60
            ? main(tr('Close the day'), close)
            : (chosen.length < maxPriorities ? main(tr('Pick one more'), () => context.push('/choose')) : null),
        [if (minute >= 16 * 60 || chosen.length >= maxPriorities) second(tr('Pick one more'), () => context.push('/choose'))],
      ),
      NowKind.close => (
        tr('Evening'),
        tr('Close the day'),
        tr('See what you finished, decide about the rest, choose where tomorrow starts. Less than a minute.'),
        Anchor('today.close', child: main(tr('Close the day'), close)),
        [second(tr('Keep working'), () => ref.read(workingLateProvider.notifier).on(ref.read(todayProvider)), ButtonKind.ghost)],
      ),
      NowKind.closed => (
        tr('Day closed'),
        tr('That was enough for today'),
        _tomorrow(ref),
        null,
        [second(tr('Keep working'), () => ref.read(workingLateProvider.notifier).on(ref.read(todayProvider)), ButtonKind.ghost)],
      ),
    };
    return Anchor(
      'today.card',
      radius: Radii.xl,
      child: Container(
        padding: const EdgeInsets.all(Space.xl),
        decoration: BoxDecoration(color: c.primarySoft, borderRadius: BorderRadius.circular(Radii.xl)),
        child: AnimatedSize(
          duration: Motion.of(context, Motion.standard),
          curve: Motion.curveOut,
          alignment: AlignmentDirectional.topStart,
          child: Swap(
            child: Column(
              key: ValueKey('${n.kind}-${t?.id}'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label, style: context.t.label.copyWith(color: c.primaryText)),
                const SizedBox(height: Space.sm),
                if (t == null)
                  Text(title, style: context.t.headline.copyWith(fontSize: 27))
                else
                  Row(
                    children: [
                      Expanded(
                        child: Pressable(
                          semanticLabel: tr('{title}, open the task', {'title': title}),
                          excludeChildSemantics: true,
                          onTap: () => context.push('/task/${t.id}'),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 44),
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              title,
                              style: context.t.headline.copyWith(fontSize: 27),
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                      CheckCircle(
                        done: false,
                        size: 30,
                        label: tr('Complete {title}', {'title': title}),
                        onTap: () => act(app, 'task.complete', {'id': t.id}),
                      ),
                    ],
                  ),
                if (detail.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.sm),
                    child: Text(detail, style: context.t.secondary),
                  ),
                if (button != null) ...[const SizedBox(height: Space.xl), button],
                if (small.isNotEmpty) ...[
                  const SizedBox(height: Space.sm),
                  Row(
                    children: [
                      for (final (i, a) in small.indexed) ...[if (i > 0) const SizedBox(width: Space.sm), Expanded(child: a)],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _focusTitle(WidgetRef ref, FocusSession f) {
    final t = f.taskId == null ? null : ref.watch(taskProvider(f.taskId!)).value;
    final b = ref.watch(booksProvider).value?.where((b) => b.id == f.bookId).firstOrNull;
    return t?.title ?? b?.title ?? (f.intention.isEmpty ? tr('One thing at a time') : f.intention);
  }

  /// The first step if there is one, otherwise how long it takes.
  static String _about(WidgetRef ref, NowItem n) {
    final t = n.task!, s = n.slot;
    final step = ref.watch(subtasksProvider(t.id)).value?.where((x) => !x.done).firstOrNull;
    return [
      if (step != null) tr('First: {step}', {'step': step.title}),
      if (t.estimateMin != null) tr('about {time}', {'time': durationText(t.estimateMin!)}),
      if (s != null) tr('planned for {time}', {'time': hhmm(s.start)}),
    ].join('  ·  ');
  }

  static String _tomorrow(WidgetRef ref) {
    final id = ref.watch(checkInsProvider).value?[CheckInKind.evening]?.nextTaskId;
    final t = id == null ? null : ref.watch(taskProvider(id)).value;
    return t == null ? tr('Tomorrow starts fresh.') : tr('Tomorrow starts with "{title}".', {'title': t.title});
  }
}

/// Whatever is due soon, as one line. The others wait behind it.
class SoonLine extends StatelessWidget {
  const SoonLine(this.items, {super.key});
  final List<SoonItem> items;
  @override
  Widget build(BuildContext context) {
    final first = items.first, more = items.length - 1;
    return AppCard(
      padding: const EdgeInsetsDirectional.fromSTEB(Space.sm, Space.xs, Space.sm, Space.xs),
      child: Row(
        children: [
          Expanded(child: _row(context, first, () => context.push(first.path))),
          if (more > 0)
            AppChip(
              tr('+{n}', {'n': more}),
              semanticLabel: tr('{n, plural, one{# more} other{# more}}', {'n': more}),
              onTap: () => showAppSheet<void>(
                context,
                title: tr('Due soon'),
                builder: (sheet) => RowGroup(
                  children: [
                    for (final s in items)
                      _row(sheet, s, () {
                        Navigator.pop(sheet);
                        context.push(s.path);
                      }),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  static Widget _row(BuildContext context, SoonItem s, VoidCallback f) =>
      ListRow(icon: lineIcon(s.icon), title: trMsg(s.title), detail: s.detail == null ? null : trMsg(s.detail!), onTap: f);
}
