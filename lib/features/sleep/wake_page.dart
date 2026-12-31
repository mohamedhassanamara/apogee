import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/services.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/sleep/alarms.dart';
import '../../domain/time/day.dart';
import '../routines/routine_pages.dart';

/// The small action that proves someone is awake.
class WakePage extends ConsumerStatefulWidget {
  const WakePage({super.key});
  @override
  ConsumerState<WakePage> createState() => _WakePageState();
}

class _WakePageState extends ConsumerState<WakePage> {
  late var seed = ref.read(nowProvider) ~/ 1000;
  var wrong = false, solved = false;

  Future<void> done([VoidCallback? then]) async {
    setState(() => solved = true);
    Feedbacks.celebrate();
    await ref.read(wakeServiceProvider).checked();
    if (!mounted) return;
    final router = GoRouter.of(context), launched = ref.read(checkInsProvider).value?.containsKey(CheckInKind.morning) ?? false;
    if (then != null) {
      router.pop();
      return then();
    }
    await Future<void>.delayed(Motion.of(context, Motion.celebration));
    if (!mounted) return;
    router.pop();
    if (!launched) await router.push('/launch');
  }

  @override
  Widget build(BuildContext context) {
    final p = AlarmPlan.puzzle(seed), check = ref.watch(sleepPlanProvider).value?.wakeCheck;
    final morning = ref.watch(routinesProvider).value?.where((r) => r.kind == RoutineKind.morning && r.enabled).firstOrNull;
    final options = {p.answer, p.answer + 1 + seed % 3, p.answer - 1 - seed % 4, p.answer + 10}.toList()..sort();
    return AppPage(
      back: false,
      children: [
        const SizedBox(height: Space.xxl),
        Icon(LucideIcons.sunrise, size: 56, color: context.c.primaryText),
        const SizedBox(height: Space.lg),
        Text(solved ? tr('You are up') : tr('Good morning'), style: context.t.title, textAlign: TextAlign.center),
        const SizedBox(height: Space.sm),
        Text(
          solved
              ? tr('Have a good start.')
              : tr('It is {time}. One small thing, then the alarm is over.', {'time': hhmm(ref.watch(minuteProvider) % 1440)}),
          style: context.t.secondary,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Space.xxl),
        if (!solved && check == WakeCheck.routine && morning != null)
          AppButton(
            tr('Start {title}', {'title': morning.title}),
            icon: LucideIcons.play,
            expand: true,
            onTap: () {
              final root = Navigator.of(context, rootNavigator: true).context;
              unawaited(done(() => startRoutine(root, ref, morning.id, RunVersion.full)));
            },
          )
        else if (!solved) ...[
          Text('${p.a} + ${p.b}', style: context.t.number(64), textAlign: TextAlign.center),
          const SizedBox(height: Space.xl),
          for (var i = 0; i < options.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: Row(
                children: [
                  for (final o in options.skip(i).take(2)) ...[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                        child: AppButton(
                          '$o',
                          kind: ButtonKind.tonal,
                          onTap: () {
                            if (o == p.answer) {
                              unawaited(done());
                              return;
                            }
                            Feedbacks.warn();
                            setState(() {
                              wrong = true;
                              seed += 17;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          Reveal(
            visible: wrong,
            child: Text(tr('Not quite. Here is another one.'), style: context.t.secondary, textAlign: TextAlign.center),
          ),
        ],
      ],
    );
  }
}
