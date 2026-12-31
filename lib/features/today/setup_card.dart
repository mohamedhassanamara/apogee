import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/read/first_steps.dart';

final _countsProvider = FutureProvider((ref) async {
  for (final t in const ['task', 'checkIn', 'review', 'pairedBrowser']) {
    ref.watch(revProvider(t));
  }
  return FirstSteps.read(ref.watch(appProvider).store);
});

/// The one next step of "Getting set up", null when it is finished or was hidden.
final firstStepProvider = Provider<FirstStep?>((ref) {
  final s = ref.watch(settingsProvider), done = ref.watch(_countsProvider).value;
  if (done == null || s.flag('setupOff')) return null;
  return FirstStep.values.where((x) => !(x == FirstStep.tool ? s.strings('tools').isNotEmpty : done.contains(x))).firstOrNull;
});

(IconData, String, String, String) firstStepText(FirstStep s) => switch (s) {
  FirstStep.finish => (LucideIcons.flag, tr('Finish one task'), tr('Press Start on Today, do it, press "The task is finished".'), '/today'),
  FirstStep.choose => (LucideIcons.star, tr('Choose your 3'), tr('Pick up to 3 things that matter today.'), '/choose'),
  FirstStep.close => (LucideIcons.moon, tr('Close a day'), tr('This evening. It takes less than a minute.'), '/close'),
  FirstStep.tool => (LucideIcons.blocks, tr('Add one tool'), tr('Habits, sleep, social media limits: only what you want.'), '/tools'),
  FirstStep.reset => (
    LucideIcons.calendarCheck,
    tr('Do your first Weekly Reset'),
    tr('Ten minutes to look back and clear the next week.'),
    '/review',
  ),
  FirstStep.laptop => (LucideIcons.laptop, tr('Try it on your laptop'), tr('Plan your week with a big screen and a mouse.'), '/mission'),
};

/// Moves on when someone does the step, not when a day has passed.
class SetupCard extends ConsumerWidget {
  const SetupCard(this.step, {super.key});
  final FirstStep step;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (icon, title, line, path) = firstStepText(step);
    final n = step.index + 1;
    return AppCard(
      onTap: step == FirstStep.finish ? null : () => context.push(path),
      padding: const EdgeInsetsDirectional.fromSTEB(Space.lg, Space.md, Space.xs, Space.md),
      child: Row(
        children: [
          Icon(icon, size: 22, color: context.c.primaryText),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('Getting set up, step {n} of {all}', {'n': n, 'all': FirstStep.values.length}), style: context.t.caption),
                Text(title, style: context.t.bodyStrong),
                Text(line, style: context.t.secondary),
              ],
            ),
          ),
          AppIconButton(
            LucideIcons.x,
            size: 18,
            color: context.c.textFaint,
            label: tr('Hide these steps'),
            onTap: () async {
              final app = ref.app;
              await ref.set('setupOff', true);
              toast(
                tr('You find everything under Learn.'),
                action: tr('Undo'),
                onAction: () => act(app, 'settings.set', {'key': 'setupOff', 'value': false}, true),
              );
            },
          ),
        ],
      ),
    );
  }
}
