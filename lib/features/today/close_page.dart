import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import 'choose_page.dart';
import 'ritual.dart';

final doneTodayProvider = FutureProvider.autoDispose(
  (ref) =>
      ref.listOf<Task>('task', where: "completed_day = ? AND status = 'done'", args: [ref.watch(todayProvider)], order: 'completed_at'),
);
final _leftProvider = FutureProvider.autoDispose((ref) {
  final d = ref.watch(todayProvider);
  return ref.listOf<Task>(
    'task',
    where: "status IN ('todo','inbox') AND (scheduled_day <= ? OR focus_day <= ?)",
    args: [d, d],
    order: 'focus_day IS NULL, priority DESC, sort_order',
  );
});

/// "Close the day": what was finished, one tap for each thing that was not, and where tomorrow starts.
class ClosePage extends ConsumerStatefulWidget {
  const ClosePage({super.key});
  @override
  ConsumerState<ClosePage> createState() => _ClosePageState();
}

class _ClosePageState extends ConsumerState<ClosePage> {
  var step = 0, journal = false;
  String? first;
  final note = TextEditingController();
  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  Future<void> close() async {
    final router = GoRouter.of(context), app = ref.app;
    final r = await act(app, 'checkin.evening', {if (note.text.trim().isNotEmpty) 'note': note.text.trim(), 'nextTaskId': ?first}, true);
    if (r == null) return;
    Feedbacks.celebrate();
    router.canPop() ? router.pop() : router.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider), tomorrow = Day.add(today, 1), c = context.c;
    final done = ref.watch(doneTodayProvider).value, left = ref.watch(_leftProvider).value;
    if (done == null || left == null) return const Scaffold();
    // Nothing left open: the middle step has nothing to ask.
    if (step == 1 && left.isEmpty) step = 2;
    // Nothing finished: no empty page, straight to what helps.
    if (step == 0 && done.isEmpty) step = left.isEmpty ? 2 : 1;
    final (title, subtitle, child, actions) = switch (step) {
      0 => (
        tr('{n, plural, one{You finished # thing} other{You finished # things}}', {'n': done.length}),
        tr('Take a moment to see it.'),
        RowGroup(
          children: [for (final t in done) ListRow(icon: LucideIcons.check, iconColor: c.successText, title: t.title)],
        ) as Widget,
        [Anchor('close.next', child: AppButton(tr('Next'), expand: true, onTap: () => setState(() => step = left.isEmpty ? 2 : 1)))],
      ),
      1 => (
        tr('Not finished today'),
        tr('One tap each. Later keeps a task without a day. Remove can be undone.'),
        Anchor(
          'close.left',
          child: AnimatedItems<Task>(
            items: left,
            idOf: (t) => t.id,
            builder: (_, t, _) => Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(t.title, style: context.t.bodyStrong)),
                        CheckCircle(
                          done: false,
                          label: tr('Complete {title}', {'title': t.title}),
                          onTap: () => ref.act('task.complete', {'id': t.id}),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.sm),
                    Row(
                      children: [
                        for (final (i, (label, f)) in <(String, VoidCallback)>[
                          (tr('Tomorrow'), () => ref.act('task.schedule', {'id': t.id, 'day': tomorrow}, true)),
                          (tr('Later'), () => ref.act('task.status', {'id': t.id, 'status': 'someday'}, true)),
                          (tr('Remove'), () => ref.act('task.stuck', {'id': t.id, 'choice': 'delete'})),
                        ].indexed) ...[
                          if (i > 0) const SizedBox(width: Space.sm),
                          Expanded(
                            flex: i == 0 ? 4 : 3,
                            child: AppButton(
                              label,
                              compact: true,
                              tight: true,
                              kind: i == 2 ? ButtonKind.ghost : ButtonKind.tonal,
                              onTap: f,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        [
          AppButton(
            left.length == 1 ? tr('Move it to tomorrow') : tr('Move all {n} to tomorrow', {'n': left.length}),
            onTap: () => ref.act('task.schedule', {
              'ids': [for (final t in left) t.id],
              'day': tomorrow,
            }, true),
          ),
        ],
      ),
      _ => (
        tr('Where does tomorrow start?'),
        tr('One clear first task makes the morning easy.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Anchor(
              'close.tomorrow',
              child: _Tomorrow(value: first, onChanged: (v) => setState(() => first = v)),
            ),
            const SizedBox(height: Space.md),
            if (journal)
              AppField(controller: note, autofocus: true, hint: tr('One line about today. Only you can read it.'), maxLines: 4, minLines: 2)
            else
              AppButton(tr('Write one line about today'), kind: ButtonKind.ghost, onTap: () => setState(() => journal = true)),
          ],
        ),
        [Anchor('close.save', child: AppButton(tr('Close the day'), expand: true, onTap: close))],
      ),
    };
    return RitualPage(
      step: step,
      steps: 3,
      title: title,
      subtitle: subtitle,
      onBack: () {
        final to = step == 2 && left.isEmpty ? 0 : step - 1;
        if (to < 0 || (to == 0 && done.isEmpty)) return context.canPop() ? context.pop() : context.go('/today');
        setState(() => step = to);
      },
      actions: actions,
      child: child,
    );
  }
}

class _Tomorrow extends ConsumerWidget {
  const _Tomorrow({required this.value, required this.onChanged});
  final String? value;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tomorrow = Day.add(ref.watch(todayProvider), 1);
    final all = [...ref.watch(candidatesProvider).value ?? const <Task>[]];
    if (all.isEmpty) return Text(tr('Nothing is waiting. Tomorrow you can start with something new.'), style: context.t.secondary);
    int rank(Task t) => t.scheduledDay == tomorrow ? 0 : (t.dueDay != null && t.dueDay!.compareTo(tomorrow) <= 0 ? 1 : 2);
    final by = [for (final (i, t) in all.indexed) (rank(t), i, t)]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
    return RowGroup(
      children: [
        for (final (_, _, t) in by.take(6))
          ListRow(
            leading: CheckCircle(done: value == t.id, label: t.title, onTap: () => onChanged(value == t.id ? null : t.id)),
            title: t.title,
            detail: [
              if (t.dueDay != null) tr('Due {day}', {'day': dayName(t.dueDay!, ref.watch(todayProvider))}),
              if (t.estimateMin != null) durationText(t.estimateMin!),
            ].join('  ·  '),
            onTap: () => onChanged(value == t.id ? null : t.id),
          ),
      ],
    );
  }
}
