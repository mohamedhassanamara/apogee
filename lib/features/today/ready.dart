import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';

/// What makes a task easy to begin: the first action, and the moment it starts.
class ReadyForm extends StatefulWidget {
  const ReadyForm({super.key, required this.title, required this.step, required this.cue});
  final String title;
  final TextEditingController step, cue;
  @override
  State<ReadyForm> createState() => _ReadyFormState();
}

class _ReadyFormState extends State<ReadyForm> {
  @override
  Widget build(BuildContext context) {
    final cues = [tr('When I sit down at my desk'), tr('After breakfast'), tr('When I come home')];
    final step = widget.step.text.trim(), cue = widget.cue.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FrogLine(widget.title),
        const SizedBox(height: Space.lg),
        Anchor(
          'ready.step',
          child: AppField(
            controller: widget.step,
            label: tr('What is the first action?'),
            hint: tr('Open the file and write one line'),
            maxLength: 300,
            action: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: Space.lg),
        Anchor(
          'ready.cue',
          child: AppField(
            controller: widget.cue,
            label: tr('If-then plan: when will you start?'),
            hint: tr('When it is 9:00 and I am at my desk'),
            maxLength: 200,
            action: TextInputAction.done,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: Space.sm),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [for (final c in cues) AppChip(c, selected: cue == c, onTap: () => setState(() => widget.cue.text = c))],
        ),
        if (step.isNotEmpty && cue.isNotEmpty) ...[
          const SizedBox(height: Space.lg),
          Text(tr('{cue}, then: {step}', {'cue': cue, 'step': step}), style: context.t.bodyStrong, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}

/// The one task that matters most, marked with a word and a sign, never by colour alone.
class FrogLine extends StatelessWidget {
  const FrogLine(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) => AppCard(
    color: context.c.primarySoft,
    child: Row(
      children: [
        Icon(frogIcon, color: context.c.primaryText),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('Your frog'), style: context.t.caption.copyWith(color: context.c.primaryText)),
              Text(title, style: context.t.bodyStrong),
            ],
          ),
        ),
      ],
    ),
  );
}

const frogIcon = LucideIcons.crown;

bool isFrog(Task t, String today) => t.frogDay != null && t.frogDay!.compareTo(today) <= 0;

/// The first open step and the moment to start, under the title of the big card.
class NextStepLines extends ConsumerWidget {
  const NextStepLines(this.t, {super.key});
  final Task t;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(subtasksProvider(t.id)).value?.where((s) => !s.done).firstOrNull;
    if (step == null && t.cue == null) return const SizedBox();
    Widget line(IconData i, String s) => Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(i, size: 17, color: context.c.primaryText),
          ),
          const SizedBox(width: Space.sm),
          Expanded(child: Text(s, style: context.t.body)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (t.cue != null) line(LucideIcons.clock, t.cue!),
        if (step != null) line(LucideIcons.footprints, tr('First: {step}', {'step': step.title})),
      ],
    );
  }
}
