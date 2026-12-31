import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../session/session_page.dart';
import 'pickers.dart';

/// "I'm stuck": five honest reasons, one way out of each.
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

    return Anchor(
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
                builder: (_) => OneLine(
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
              if (page.mounted) await startSession(page, app, task: t, min: smallStart);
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
            icon: LucideIcons.wind,
            title: tr('It is not important anymore'),
            detail: tr('Remove it. That is a good decision too.'),
            onTap: () {
              close();
              say({'choice': 'delete'});
            },
          ),
        ],
      ),
    );
  }
}

/// One question, one line, one button.
class OneLine extends StatefulWidget {
  const OneLine({super.key, required this.hint, required this.action, required this.onSave, this.value = ''});
  final String hint, action, value;
  final ValueChanged<String> onSave;
  @override
  State<OneLine> createState() => _OneLineState();
}

class _OneLineState extends State<OneLine> {
  late final c = TextEditingController(text: widget.value);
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
