import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/tasks/capture_parser.dart';
import '../../domain/tasks/recurrence.dart';
import '../../domain/tasks/vague.dart';
import '../../domain/time/day.dart';

Future<void> showCapture(BuildContext context, {String? projectId, String? day, bool today = false}) => showAppSheet<void>(
  context,
  title: today ? tr('What do you want to get done?') : null,
  builder: (_) => CaptureForm(projectId: projectId, day: day, today: today),
);

/// One line, understood on the device. Every recognised part is a chip that can be switched back to plain text.
class CaptureForm extends ConsumerStatefulWidget {
  const CaptureForm({super.key, this.projectId, this.day, this.today = false});
  final String? projectId, day;

  /// Straight into today's 3, for someone who has nothing yet.
  final bool today;
  @override
  ConsumerState<CaptureForm> createState() => _CaptureFormState();
}

class _CaptureFormState extends ConsumerState<CaptureForm> {
  final text = TextEditingController();
  final focus = FocusNode();
  final ignore = <int>{};
  var added = 0;

  @override
  void dispose() {
    text.dispose();
    first.dispose();
    focus.dispose();
    super.dispose();
  }

  String label(CapturePart p) => switch (p.kind) {
    PartKind.day => dayName(p.value as String, ref.read(todayProvider)),
    PartKind.due => tr('Due {day}', {'day': dayName(p.value as String, ref.read(todayProvider))}),
    PartKind.time => hhmm(p.value as int),
    PartKind.duration => durationText(p.value as int),
    PartKind.priority => priorityText(p.value as int),
    PartKind.tag => '#${p.value}',
    PartKind.energy => energyText(Energy.values.byName(p.value as String)),
    PartKind.recurrence => recurrenceText((p.value as Recurrence).toJson()),
  };
  static const icons = {
    PartKind.day: LucideIcons.calendar,
    PartKind.due: LucideIcons.flag,
    PartKind.time: LucideIcons.clock,
    PartKind.duration: LucideIcons.hourglass,
    PartKind.priority: LucideIcons.signal,
    PartKind.energy: LucideIcons.zap,
    PartKind.recurrence: LucideIcons.repeat,
  };

  final first = TextEditingController();

  /// Open titles get one optional question, once. Saving again skips it.
  var asking = false;
  static bool _several(String s) => s.trim().split('\n').where((l) => l.trim().isNotEmpty).length > 1;

  Future<void> save({required bool more}) async {
    if (text.text.trim().isEmpty) return;
    final app = ref.app, navigator = Navigator.of(context);
    if (_several(text.text)) {
      final r = await act(app, 'task.paste', {
        'text': text.text,
        'data': {'projectId': ?widget.projectId, 'scheduledDay': ?widget.day},
      });
      if (r != null) navigator.pop();
      return;
    }
    final title = CaptureParser(today: ref.read(todayProvider)).parse(text.text.trim(), ignore: ignore).title;
    if (!asking && !more && ref.read(settingsProvider).flag('askFirstStep') && Vague.isVague(title)) {
      return setState(() => asking = true);
    }
    final r = await act(app, 'task.capture', {
      'text': text.text.trim(),
      'ignore': ignore.toList(),
      if (first.text.trim().isNotEmpty) 'firstStep': first.text.trim(),
      if (widget.today) 'today': true,
      'data': {'projectId': ?widget.projectId, 'scheduledDay': ?widget.day},
    }, more);
    if (r == null || !mounted) return;
    if (more) {
      setState(() {
        added++;
        text.clear();
        ignore.clear();
      });
      focus.requestFocus();
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final leading = text.text.length - text.text.trimLeft().length;
    final c = CaptureParser(today: ref.watch(todayProvider)).parse(text.text.trimLeft(), ignore: ignore);
    final parts = [...c.parts]..sort((a, b) => a.start.compareTo(b.start));
    final off = CaptureParser(today: ref.watch(todayProvider)).parse(text.text.trimLeft()).parts.where((p) => ignore.contains(p.start));
    final empty = text.text.trim().isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Anchor(
          'capture.field',
          child: AppField(
            controller: text,
            focusNode: focus,
            autofocus: true,
            hint: tr('What is on your mind?'),
            action: TextInputAction.done,
            onChanged: (_) => setState(() {
              if (leading > 0) ignore.clear();
              if (text.text.isEmpty) ignore.clear();
            }),
            onSubmitted: (_) => save(more: false),
            maxLines: 5,
            minLines: 1,
          ),
        ),
        Reveal(
          visible: asking,
          child: Padding(
            padding: const EdgeInsets.only(top: Space.lg),
            child: AppField(
              controller: first,
              label: tr('What is the first small step? (optional)'),
              hint: tr('Open the folder and list what is missing'),
              action: TextInputAction.done,
              onSubmitted: (_) => save(more: false),
            ),
          ),
        ),
        AnimatedSize(
          duration: Motion.of(context, Motion.standard),
          curve: Motion.curveOut,
          alignment: AlignmentDirectional.topStart,
          child: Padding(
            padding: const EdgeInsets.only(top: Space.md),
            child: parts.isEmpty && off.isEmpty
                ? Text(
                    empty
                        ? tr('For example: Send report tomorrow 3pm')
                        : tr('Goes to your Inbox. You can add a day or a time, like "tomorrow 3pm".'),
                    style: context.t.caption,
                  )
                : Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.sm,
                    children: [
                      for (final p in parts)
                        AppChip(
                          label(p),
                          icon: icons[p.kind],
                          selected: true,
                          onRemove: () => setState(() => ignore.add(p.start)),
                          removeLabel: tr('Keep "{text}" as plain text', {'text': label(p)}),
                        ),
                      for (final p in off) AppChip(label(p), icon: icons[p.kind], onTap: () => setState(() => ignore.remove(p.start))),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: Space.lg),
        Row(
          children: [
            Expanded(
              child: AppButton(
                added == 0 ? tr('Add another') : tr('{n} added, next', {'n': added}),
                kind: ButtonKind.tonal,
                onTap: empty ? null : () => save(more: true),
              ),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Anchor(
                'capture.save',
                child: AppButton(
                  tr('Save'),
                  onTap: empty && added == 0 ? null : (empty ? () => Navigator.pop(context) : () => save(more: false)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
