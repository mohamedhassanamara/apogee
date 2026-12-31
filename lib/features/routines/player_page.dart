import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/routines/player.dart';
import '../../platform/device.dart';

/// One step at a time. The remaining time always comes from stored timestamps, so leaving the app changes nothing.
class PlayerPage extends ConsumerStatefulWidget {
  const PlayerPage({super.key});
  @override
  ConsumerState<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends ConsumerState<PlayerPage> {
  late final Timer timer;
  RoutineRun? last;
  String? cued, spoken;

  @override
  void initState() {
    super.initState();
    unawaited(Device.keepAwake(on: true, by: 'player'));
    timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted && last?.status == RunStatus.running) setState(() {});
    });
  }

  @override
  void dispose() {
    timer.cancel();
    unawaited(Device.keepAwake(on: false, by: 'player'));
    unawaited(Device.stopSpeaking());
    super.dispose();
  }

  Future<void> next(RoutineRun run, {required bool done}) async {
    Feedbacks.done();
    await ref.act('routine.next', {'runId': run.id, 'step': run.stepIndex, 'done': done}, true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, app = ref.app;
    final active = ref.watch(activeRunProvider);
    if (active.value != null) last = active.value;
    final run = active.value;
    if (run == null) {
      if (!active.hasValue || (active.isLoading && last == null)) return const Scaffold();
      return _Finished(last, onClose: () => context.pop());
    }
    final routine = ref.watch(routinesProvider).value?.where((r) => r.id == run.routineId).firstOrNull;
    final steps = RoutinePlayer.stepsFor(ref.watch(stepsProvider).value?[run.routineId] ?? const [], run.version);
    if (routine == null || run.stepIndex >= steps.length) return const Scaffold();
    final step = steps[run.stepIndex], after = steps.elementAtOrNull(run.stepIndex + 1);
    final now = app.clock.now();
    final left = RoutinePlayer.remainingSec(run, step, now), total = RoutinePlayer.secondsOf(step, run.version) + run.stepExtraSec;
    final paused = run.pausedAt != null, over = left <= 0;
    final rest = steps.skip(run.stepIndex + 1).fold<int>(0, (s, x) => s + RoutinePlayer.secondsOf(x, run.version)) + (left > 0 ? left : 0);
    final end = app.clock.minuteOf(now + rest * 1000);
    final key = '${run.id}:${run.stepIndex}';
    if (over && step.hasTimer && cued != key) {
      cued = key;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Feedbacks.warn();
        Feedbacks.play(Sfx.soft);
      });
    }
    if (spoken != key && ref.read(settingsProvider).flag('voice')) {
      spoken = key;
      unawaited(Device.speak(step.title));
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.lg),
          child: Column(
            children: [
              Row(
                children: [
                  AppIconButton(LucideIcons.x, label: tr('Close, the routine keeps running'), onTap: () => context.pop()),
                  Expanded(
                    child: Text(
                      routine.title,
                      style: context.t.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AppIconButton(
                    LucideIcons.square,
                    size: 18,
                    label: tr('Stop routine'),
                    onTap: () async {
                      final router = GoRouter.of(context);
                      if (await confirm(
                        context,
                        title: tr('Stop this routine?'),
                        body: tr('What you did today still counts for your day. You can start it again any time.'),
                        action: tr('Stop'),
                      )) {
                        await act(app, 'routine.abandon', {'runId': run.id}, true);
                        router.pop();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: Space.md),
              Row(
                children: [
                  for (var i = 0; i < steps.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: AnimatedContainer(
                          duration: Motion.of(context, Motion.standard),
                          height: 5,
                          decoration: BoxDecoration(
                            color: i < run.stepIndex ? c.success : (i == run.stepIndex ? c.primary : c.line),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: Center(
                        child: Swap(
                          child: Column(
                            key: ValueKey(key),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(step.title, style: context.t.title, textAlign: TextAlign.center),
                              const SizedBox(height: Space.xxl),
                              if (step.hasTimer)
                                ProgressRing(
                                  value: over ? 1 : 1 - left / total,
                                  size: (box.maxHeight * 0.5).clamp(170, 270),
                                  stroke: 14,
                                  color: over ? c.warning : c.primary,
                                  duration: const Duration(milliseconds: 260),
                                  label: tr('{n} minutes left', {'n': (left / 60).ceil().clamp(0, 999)}),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        over ? '+${clock(-left)}' : clock(left),
                                        style: context.t.number(50).copyWith(color: over ? c.warningText : null),
                                      ),
                                      AnimatedOpacity(
                                        opacity: paused ? 1 : 0,
                                        duration: Motion.quick,
                                        child: Text(tr('paused'), style: context.t.secondary),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                Icon(LucideIcons.circleCheckBig, size: 90, color: c.primary),
                              const SizedBox(height: Space.xl),
                              Text(tr('Finished around {time}', {'time': hhmmOf(end)}), style: context.t.secondary),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedOpacity(
                duration: Motion.standard,
                opacity: after == null ? 0 : 1,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Space.lg),
                  child: Text(
                    after == null ? '' : tr('Next: {title}', {'title': after.title}),
                    style: context.t.label.copyWith(color: c.textMuted),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Side(LucideIcons.skipForward, tr('Skip'), () => next(run, done: false)),
                  Anchor(
                    'player.done',
                    radius: Radii.pill,
                    child: Pressable(
                      semanticLabel: tr('Step done'),
                      scale: 0.93,
                      onTap: () => next(run, done: true),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                        child: Icon(LucideIcons.check, size: 38, color: c.onPrimary),
                      ),
                    ),
                  ),
                  if (step.hasTimer)
                    _Side(LucideIcons.plus, tr('1 min'), () => ref.act('routine.extend', {'runId': run.id, 'sec': 60}, true))
                  else
                    const SizedBox(width: 72),
                ],
              ),
              const SizedBox(height: Space.sm),
              AppButton(
                paused ? tr('Continue') : tr('Pause'),
                icon: paused ? LucideIcons.play : LucideIcons.pause,
                kind: ButtonKind.ghost,
                onTap: () => ref.act(paused ? 'routine.resume' : 'routine.pause', {'runId': run.id}, true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String clock(int sec) => '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')}';
String hhmmOf(int m) => '${(m ~/ 60 % 24).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

class _Side extends StatelessWidget {
  const _Side(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    semanticLabel: label,
    excludeChildSemantics: true,
    onTap: onTap,
    child: SizedBox(
      width: 72,
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(color: context.c.surface, shape: BoxShape.circle),
            child: Icon(icon, size: 22),
          ),
          const SizedBox(height: Space.xs),
          Text(label, style: context.t.caption),
        ],
      ),
    ),
  );
}

class _Finished extends ConsumerWidget {
  const _Finished(this.run, {required this.onClose});
  final RoutineRun? run;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = run?.id;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: FutureBuilder(
            future: id == null ? null : ref.app.store.get<RoutineRun>(id),
            builder: (context, s) {
              final r = s.data;
              final min = r?.endedAt == null ? 0 : ((r!.endedAt! - r.startedAt) / 60000).round();
              return Column(
                children: [
                  const Spacer(),
                  Reveal(visible: true, child: Icon(LucideIcons.circleCheckBig, size: 84, color: context.c.success)),
                  const SizedBox(height: Space.xl),
                  Text(tr('All steps done'), style: context.t.title, textAlign: TextAlign.center),
                  const SizedBox(height: Space.sm),
                  if (r != null)
                    Text(
                      [
                        tr('{n, plural, one{# step} other{# steps}}', {'n': r.doneSteps.length}),
                        if (min > 0) tr('{n} minutes', {'n': min}),
                        if (r.skippedSteps.isNotEmpty) tr('{n} skipped', {'n': r.skippedSteps.length}),
                      ].join('  ·  '),
                      style: context.t.secondary,
                    ),
                  const Spacer(),
                  AppButton(tr('Back to today'), expand: true, onTap: onClose),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
