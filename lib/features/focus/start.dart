import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/tasks/clarity.dart';
import '../tasks/stuck.dart';
import '../../data/commands/commands.dart';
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
    if (task != null && !await mayBegin(context, app, task)) return;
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

/// The two questions before a start, and both are rare: too many tasks begun, and a title that hides the first action.
Future<bool> mayBegin(BuildContext context, AppCommands app, Task task) async {
  final s = app.settings.current, limit = s.integer('openLimit');
  if (limit > 0 && task.actualMin == 0) {
    final begun = await app.store.list<Task>(where: "status = 'todo' AND actual_min > 0", order: 'updated_at DESC');
    if (begun.length >= limit) {
      if (!context.mounted) return false;
      if (await showAppSheet<bool>(
            context,
            title: tr('{n, plural, one{# task is begun already} other{# tasks are begun already}}', {'n': begun.length}),
            builder: (sheet) => _Begun(limit, sheet),
          ) !=
          true) {
        return false;
      }
    }
  }
  if (s.strings('stepAsked').contains(task.id)) return true;
  final steps = await app.store.list<Subtask>(where: 'task_id = ? AND done = 0', args: [task.id], limit: 1);
  if (!Clarity.isVague(task.title, estimateMin: task.estimateMin, notes: task.notes, hasSteps: steps.isNotEmpty)) return true;
  if (!context.mounted) return false;
  final step = await showAppSheet<String>(context, title: tr('What is the first action?'), builder: (_) => _FirstStep(task));
  if (step == null) return false;
  return await act(app, 'task.prepare', {'id': task.id, 'step': step}, true) != null;
}

/// Finishing one makes room for the next. It is a question, not a wall.
class _Begun extends ConsumerWidget {
  const _Begun(this.limit, this.sheet);
  final int limit;
  final BuildContext sheet;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(begunProvider).value ?? const <Task>[];
    final room = list.length < limit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr('Your limit is {n}. Finish one or let one wait, and there is room for the next.', {'n': limit}),
          style: context.t.secondary,
        ),
        const SizedBox(height: Space.lg),
        for (final t in list)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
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
                      AppChip(tr('Done already'), onTap: () => ref.act('task.complete', {'id': t.id}, true)),
                      AppChip(tr('Someday'), onTap: () => ref.act('task.status', {'id': t.id, 'status': 'someday'}, true)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: Space.sm),
        Anchor(
          'limit.go',
          child: AppButton(
            room ? tr('Start') : tr('Start anyway'),
            kind: room ? ButtonKind.primary : ButtonKind.ghost,
            onTap: () => Navigator.pop(sheet, true),
          ),
        ),
      ],
    );
  }
}

/// Work was done on these, and they are not finished.
final begunProvider = FutureProvider.autoDispose(
  (ref) => ref.listOf<Task>('task', where: "status = 'todo' AND actual_min > 0", order: 'updated_at DESC'),
);

class _FirstStep extends StatefulWidget {
  const _FirstStep(this.task);
  final Task task;
  @override
  State<_FirstStep> createState() => _FirstStepState();
}

class _FirstStepState extends State<_FirstStep> {
  final c = TextEditingController();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void go(String step) => Navigator.pop(context, step);
    final step = c.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr('"{title}" is a topic. Something you can see yourself doing is easier to start.', {'title': widget.task.title}),
          style: context.t.secondary,
        ),
        const SizedBox(height: Space.lg),
        Anchor(
          'step.first',
          child: AppField(
            controller: c,
            autofocus: true,
            hint: tr('Write three words for the headline'),
            maxLength: 300,
            action: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => step.isEmpty ? null : go(step),
          ),
        ),
        const SizedBox(height: Space.lg),
        Anchor(
          'step.start',
          child: AppButton(tr('Start with this'), icon: LucideIcons.play, onTap: step.isEmpty ? null : () => go(step)),
        ),
        const SizedBox(height: Space.xs),
        AppButton(tr('It is clear to me'), kind: ButtonKind.ghost, onTap: () => go('')),
      ],
    );
  }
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
