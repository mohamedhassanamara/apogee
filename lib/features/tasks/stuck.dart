import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import 'pickers.dart';

/// After three postponements: a calm question, four ways out.
Future<void> showStuck(BuildContext context, WidgetRef ref, Task t) {
  final app = ref.app, today = ref.read(todayProvider);
  return showAppSheet<void>(
    context,
    title: tr('What does this task need?'),
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr('"{title}" moved {n} times. That usually means it is too big, badly timed, or not important right now.', {
            'title': t.title,
            'n': t.postponeCount,
          }),
          style: sheet.t.secondary,
        ),
        const SizedBox(height: Space.lg),
        RowGroup(
          children: [
            ListRow(
              icon: LucideIcons.split,
              title: tr('Split it'),
              detail: tr('Two or three smaller first steps'),
              onTap: () {
                Navigator.pop(sheet);
                showAppSheet<void>(
                  context,
                  title: tr('Split "{title}"', {'title': t.title}),
                  builder: (_) => _Split(t, app: ref),
                );
              },
            ),
            ListRow(
              icon: LucideIcons.calendarClock,
              title: tr('Give it a fixed time'),
              detail: tr('Auto-plan will not move it'),
              onTap: () async {
                Navigator.pop(sheet);
                final day = await pickDay(context, title: tr('Which day?'), today: today, clearable: false);
                if (day?.value == null || !context.mounted) return;
                final min = await pickTime(context, title: tr('What time?'), initial: 9 * 60);
                if (min != null) await act(app, 'task.stuck', {'id': t.id, 'choice': 'schedule', 'day': day!.value, 'min': min});
              },
            ),
            ListRow(
              icon: LucideIcons.cloud,
              title: tr('Someday'),
              detail: tr('Out of sight, not lost'),
              onTap: () {
                Navigator.pop(sheet);
                act(app, 'task.stuck', {'id': t.id, 'choice': 'someday'});
              },
            ),
            ListRow(
              icon: LucideIcons.trash2,
              title: tr('Delete it'),
              detail: tr('30 days in the trash'),
              onTap: () {
                Navigator.pop(sheet);
                act(app, 'task.stuck', {'id': t.id, 'choice': 'delete'});
              },
            ),
          ],
        ),
        const SizedBox(height: Space.sm),
        AppButton(
          tr('Keep it as it is'),
          kind: ButtonKind.ghost,
          onTap: () {
            Navigator.pop(sheet);
            act(app, 'task.stuck', {'id': t.id, 'choice': 'keep'}, true);
          },
        ),
      ],
    ),
  );
}

class _Split extends StatefulWidget {
  const _Split(this.task, {required this.app});
  final Task task;
  final WidgetRef app;
  @override
  State<_Split> createState() => _SplitState();
}

class _SplitState extends State<_Split> {
  final parts = [TextEditingController(), TextEditingController(), TextEditingController()];
  late final commands = widget.app.app;
  @override
  void dispose() {
    for (final p in parts) {
      p.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filled = parts.where((p) => p.text.trim().isNotEmpty).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, p) in parts.indexed) ...[
          AppField(
            controller: p,
            autofocus: i == 0,
            hint: [tr('First small step'), tr('Then'), tr('Then (optional)')][i],
            onChanged: (_) => setState(() {}),
            action: TextInputAction.next,
          ),
          const SizedBox(height: Space.sm),
        ],
        const SizedBox(height: Space.sm),
        AppButton(
          tr('Split'),
          onTap: filled < 2
              ? null
              : () {
                  Navigator.pop(context);
                  act(commands, 'task.stuck', {
                    'id': widget.task.id,
                    'choice': 'split',
                    'parts': [for (final p in parts) p.text],
                  });
                },
        ),
      ],
    );
  }
}
