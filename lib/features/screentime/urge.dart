import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/screentime/urges.dart';
import '../../domain/time/day.dart';

String feelingText(Feeling f) => switch (f) {
  Feeling.bored => tr('Bored'),
  Feeling.tired => tr('Tired'),
  Feeling.stressed => tr('Stressed'),
  Feeling.lonely => tr('Lonely'),
  Feeling.need => tr('I need something there'),
};
IconData feelingIcon(Feeling f) => switch (f) {
  Feeling.bored => LucideIcons.meh,
  Feeling.tired => LucideIcons.moon,
  Feeling.stressed => LucideIcons.wind,
  Feeling.lonely => LucideIcons.users,
  Feeling.need => LucideIcons.search,
};

/// One idea per answer, never an instruction.
String feelingIdea(Feeling f) => switch (f) {
  Feeling.bored => tr('Something small with your hands or your feet works well now.'),
  Feeling.tired => tr('Five minutes with closed eyes give more than a feed.'),
  Feeling.stressed => tr('Write down what is going round in your head. One line is enough.'),
  Feeling.lonely => tr('Write to one person instead of looking at a hundred.'),
  Feeling.need => tr('Then open it, do that one thing, and close it again.'),
};
String _part(DayPart p) => switch (p) {
  DayPart.morning => tr('Mostly in the morning.'),
  DayPart.afternoon => tr('Mostly in the afternoon.'),
  DayPart.evening => tr('Mostly in the evening.'),
  DayPart.night => tr('Mostly at night.'),
};

class FeelingPicker extends StatelessWidget {
  const FeelingPicker({super.key, required this.value, required this.onChanged});
  final Feeling? value;
  final ValueChanged<Feeling?> onChanged;
  @override
  Widget build(BuildContext context) => Anchor(
    'urge.feeling',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr('What is it right now?'), style: context.t.section),
        const SizedBox(height: Space.md),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final f in Feeling.values)
              AppChip(
                feelingText(f),
                icon: feelingIcon(f),
                selected: f == value,
                onTap: () {
                  Feedbacks.select();
                  onChanged(f == value ? null : f);
                },
              ),
          ],
        ),
        if (value != null) ...[const SizedBox(height: Space.md), Text(feelingIdea(value!), style: context.t.secondary)],
      ],
    ),
  );
}

/// The last seven days, today included.
final urgePatternProvider = FutureProvider<UrgePattern>((ref) async {
  final clock = ref.watch(appProvider).clock;
  final l = await ref.listOf<Urge>('urge', where: 'logical_day > ?', args: [Day.add(ref.watch(todayProvider), -7)]);
  return UrgePattern.of(l, clock.minuteOf);
});

/// What was behind the wish to scroll, as counts and one plain sentence.
class UrgeCard extends ConsumerWidget {
  const UrgeCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(urgePatternProvider).value, c = context.c, t = context.t;
    if (p == null) return const SizedBox();
    final rows = p.counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = p.top, part = p.part;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(tr('Urge check')),
        Anchor(
          'urge.card',
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (p.total == 0)
                  Text(
                    tr('Do you feel like scrolling? Take ten seconds and name what is behind it. After a week you see your pattern.'),
                    style: t.secondary,
                  )
                else ...[
                  Text(
                    top == null
                        ? tr('{n, plural, one{# check} other{# checks}} in seven days', {'n': p.total})
                        : tr('Most often: {feeling}', {'feeling': feelingText(top)}),
                    style: t.section,
                  ),
                  if (part != null) Text(_part(part), style: t.secondary),
                  const SizedBox(height: Space.md),
                  for (final e in rows)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.md),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(feelingIcon(e.key), size: 17, color: c.calmText),
                              const SizedBox(width: Space.sm),
                              Expanded(child: Text(feelingText(e.key), style: t.label)),
                              Text('${e.value}', style: t.secondary),
                            ],
                          ),
                          const SizedBox(height: Space.xs),
                          ProgressLine(value: e.value / rows.first.value, color: c.calm, label: feelingText(e.key)),
                        ],
                      ),
                    ),
                  Text(tr('It stayed closed {a} of {b} times.', {'a': p.closed, 'b': p.total}), style: t.secondary),
                ],
                const SizedBox(height: Space.md),
                Anchor(
                  'urge.start',
                  child: AppButton(
                    tr('I feel like scrolling'),
                    icon: LucideIcons.wind,
                    kind: ButtonKind.calm,
                    onTap: () => context.push('/urge'),
                  ),
                ),
                const SizedBox(height: Space.sm),
                Text(tr('Your answers stay on this iPhone. The laptop never sees them.'), style: t.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
