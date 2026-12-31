import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/tasks/planner.dart' show isStuck;
import '../../domain/time/day.dart';
import '../focus/start.dart';
import 'pickers.dart';

/// "I'm stuck": every honest reason has one way out. A task that moved three times asks by itself.
Future<void> showStuck(BuildContext context, WidgetRef ref, Task t) => showAppSheet<void>(
  context,
  title: tr('What is in the way?'),
  builder: (_) => _Reasons(t, page: context, app: ref),
);

class _Reasons extends ConsumerWidget {
  const _Reasons(this.t, {required this.page, required this.app});
  final Task t;
  final BuildContext page;

  /// The page's own ref: this sheet is closed before the work is done.
  final WidgetRef app;

  /// A running session on this task ends first, so nothing keeps counting on a task that moved away.
  Future<bool> settle() async {
    final f = app.read(activeFocusProvider).value;
    return f?.taskId != t.id || await app.act('focus.finish', {'outcome': FocusOutcome.partly.name}, true) != null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void close() => Navigator.pop(context);
    Future<void> say(Map<String, Object?> args) async {
      final commands = app.app;
      if (await settle()) await act(commands, 'task.stuck', {'id': t.id, ...args});
    }

    final asked = isStuck(t);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (asked) ...[
          Text(
            tr('"{title}" moved {n} times. That usually means it is too big, badly timed, or not important right now.', {
              'title': t.title,
              'n': t.postponeCount,
            }),
            style: context.t.secondary,
          ),
          const SizedBox(height: Space.lg),
        ],
        Anchor(
          'stuck.reasons',
          child: RowGroup(
            children: [
              ListRow(
                icon: LucideIcons.split,
                title: tr('It is too big'),
                detail: tr('Split it into smaller tasks'),
                onTap: () {
                  close();
                  showAppSheet<void>(
                    page,
                    title: tr('Split it into smaller tasks'),
                    builder: (_) => _Split(onSave: (parts) => say({'choice': 'split', 'parts': parts})),
                  );
                },
              ),
              ListRow(
                icon: LucideIcons.circleHelp,
                title: tr('I\'m not sure how'),
                detail: tr('Write the question to answer first'),
                onTap: () {
                  close();
                  showAppSheet<void>(
                    page,
                    title: tr('What do you need to find out first?'),
                    builder: (_) => _OneLine(
                      hint: tr('Who can tell me which form I need?'),
                      action: tr('Make it the first step'),
                      onSave: (v) => app.act('task.stuck', {'id': t.id, 'choice': 'question', 'text': v}),
                    ),
                  );
                },
              ),
              ListRow(
                icon: LucideIcons.batteryLow,
                title: tr('I don\'t feel like it'),
                detail: tr('Do just 5 minutes, then decide'),
                onTap: () async {
                  close();
                  if (app.read(activeFocusProvider).value?.taskId == t.id) {
                    await app.act('focus.cancel', const {}, true);
                  }
                  if (page.mounted) await startFocusOn(page, app, task: t, min: smallStart);
                },
              ),
              ListRow(
                icon: LucideIcons.hourglass,
                title: tr('I\'m waiting for someone'),
                detail: tr('Choose a day to follow up'),
                onTap: () async {
                  close();
                  final today = app.read(todayProvider);
                  final day = await pickDay(page, title: tr('When will you follow up?'), today: Day.add(today, 1), clearable: false);
                  if (day?.value != null) await say({'choice': 'waiting', 'day': day!.value});
                },
              ),
              ListRow(
                icon: LucideIcons.calendarClock,
                title: tr('The moment is never right'),
                detail: tr('Give it a fixed time. Auto-plan will not move it.'),
                onTap: () async {
                  close();
                  final day = await pickDay(page, title: tr('Which day?'), today: app.read(todayProvider), clearable: false);
                  if (day?.value == null || !page.mounted) return;
                  final min = await pickTime(page, title: tr('What time?'), initial: 9 * 60);
                  if (min != null) await say({'choice': 'schedule', 'day': day!.value, 'min': min});
                },
              ),
              ListRow(
                icon: LucideIcons.cloud,
                title: tr('Not now'),
                detail: tr('Move it to Someday. Out of sight, not lost.'),
                onTap: () {
                  close();
                  say({'choice': 'someday'});
                },
              ),
              ListRow(
                icon: LucideIcons.trash2,
                title: tr('It is not important anymore'),
                detail: tr('Delete it. It stays in the trash for 30 days.'),
                onTap: () {
                  close();
                  say({'choice': 'delete'});
                },
              ),
            ],
          ),
        ),
        if (asked) ...[
          const SizedBox(height: Space.sm),
          AppButton(
            tr('Keep it as it is'),
            kind: ButtonKind.ghost,
            onTap: () {
              close();
              app.act('task.stuck', {'id': t.id, 'choice': 'keep'}, true);
            },
          ),
        ],
      ],
    );
  }
}

/// One question, one line, one button.
class _OneLine extends StatefulWidget {
  const _OneLine({required this.hint, required this.action, required this.onSave});
  final String hint, action;
  final ValueChanged<String> onSave;
  @override
  State<_OneLine> createState() => _OneLineState();
}

class _OneLineState extends State<_OneLine> {
  late final c = TextEditingController();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  void save() {
    if (c.text.trim().isEmpty) return;
    Navigator.pop(context);
    widget.onSave(c.text.trim());
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppField(
        controller: c,
        autofocus: true,
        hint: widget.hint,
        action: TextInputAction.done,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => save(),
      ),
      const SizedBox(height: Space.lg),
      AppButton(widget.action, onTap: c.text.trim().isEmpty ? null : save),
    ],
  );
}

class _Split extends StatefulWidget {
  const _Split({required this.onSave});
  final ValueChanged<List<String>> onSave;
  @override
  State<_Split> createState() => _SplitState();
}

class _SplitState extends State<_Split> {
  final parts = [TextEditingController(), TextEditingController(), TextEditingController()];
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
            hint: [tr('First, something you can do today'), tr('Then'), tr('Then (optional)')][i],
            onChanged: (_) => setState(() {}),
            action: TextInputAction.next,
          ),
          const SizedBox(height: Space.sm),
        ],
        const SizedBox(height: Space.sm),
        AppButton(
          tr('Split it'),
          onTap: filled < 2
              ? null
              : () {
                  Navigator.pop(context);
                  widget.onSave([for (final p in parts) p.text]);
                },
        ),
      ],
    );
  }
}
