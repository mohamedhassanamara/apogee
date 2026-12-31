import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../tasks/stuck.dart';
import 'soundscape.dart';

/// "Just 5 minutes": the smallest honest start.
const smallStart = 5;

/// The length of the last session, or less when the task needs less.
int focusLength(WidgetRef ref, Task? t) {
  final usual = ref.watch(settingsProvider).integer('focusMin');
  return (t?.estimateMin ?? usual).clamp(smallStart, usual);
}

/// One tap from anywhere to a running timer. What is already running is opened instead.
Future<void> startFocusOn(BuildContext context, WidgetRef ref, {Task? task, String? bookId, int? min}) async {
  final app = ref.app, router = GoRouter.of(context), running = ref.read(activeFocusProvider).value;
  if (running == null) {
    final usual = app.settings.current.integer('focusMin');
    final length = min ?? (task?.estimateMin ?? usual).clamp(smallStart, usual);
    final r = await act(app, 'focus.start', {
      'taskId': ?task?.id,
      'bookId': ?bookId,
      'plannedMin': length,
      'breakMin': (length / 5).round().clamp(3, 30),
    }, true);
    if (r == null) return;
    await startChosenSoundscape(ref);
  } else if (task == null || running.taskId != task.id) {
    toast(tr('This session is still running. Finish it first.'));
  }
  router.go('/focus');
}

/// Two ways into a task that is hard to begin.
class HardStart extends ConsumerWidget {
  const HardStart(this.task, {super.key});
  final Task task;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: Space.sm,
    runSpacing: Space.sm,
    children: [
      Anchor(
        'start.five',
        child: AppChip(
          tr('Just 5 minutes'),
          icon: LucideIcons.feather,
          onTap: () => startFocusOn(context, ref, task: task, min: smallStart),
        ),
      ),
      Anchor(
        'start.stuck',
        child: AppChip(tr('I\'m stuck'), icon: LucideIcons.lifeBuoy, onTap: () => showStuck(context, ref, task)),
      ),
    ],
  );
}
