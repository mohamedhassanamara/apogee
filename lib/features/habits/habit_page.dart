import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/habits/habits.dart';
import '../../domain/time/day.dart';
import 'habits_view.dart';

class HabitPage extends ConsumerWidget {
  const HabitPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider).value, today = ref.watch(todayProvider);
    final h = habits?.where((h) => h.id == id).firstOrNull;
    if (h == null)
      return AppPage(
        children: [
          if (habits != null)
            EmptyState(icon: LucideIcons.sprout, title: tr('This habit is archived'), body: tr('You can bring it back from Me, Archive.')),
        ],
      );
    final logs = levelsOf(ref.watch(habitLogsProvider).value, id);
    final streak = HabitEngine.streak(h, logs, today), rate = HabitEngine.successRate(h, logs, today, 28);
    final suggestion = HabitEngine.suggest(h, logs, today);
    final from = Day.weekStart(Day.add(today, -17 * 7)), days = Day.range(from, Day.add(Day.weekStart(today), 6));
    final log = ref.watch(habitLogsProvider).value?[id]?[today];
    return AppPage(
      title: h.title,
      subtitle: [scheduleText(h), if (h.cue.isNotEmpty) h.cue, ?h.identity].join('  ·  '),
      actions: [
        Anchor(
          'habit.edit',
          child: AppIconButton(LucideIcons.pencil, size: 20, label: tr('Edit habit'), onTap: () => context.push('/habit-edit?id=$id')),
        ),
        AppIconButton(
          LucideIcons.archive,
          size: 20,
          label: tr('Archive habit'),
          onTap: () {
            context.pop();
            ref.act('habit.archive', {'id': id});
          },
        ),
      ],
      bottomPadding: Space.xxxl,
      children: [
        AppCard(
          child: Row(
            children: [
              ProgressRing(
                value: h.strength / 100,
                size: 108,
                stroke: 10,
                color: areaColor(context, h.color),
                label: tr('Strength {n} of 100', {'n': h.strength.round()}),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedNumber(h.strength.round(), style: context.t.number(28)),
                    Text(tr('strength'), style: context.t.caption),
                  ],
                ),
              ),
              const SizedBox(width: Space.xl),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('{n, plural, =0{Ready for a new run} one{# in a row} other{# in a row}}', {'n': streak}),
                      style: context.t.section,
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      rate == null
                          ? tr('Success rate appears after four weeks.')
                          : tr('{n}% kept in four weeks', {'n': (rate * 100).round()}),
                      style: context.t.secondary,
                    ),
                    const SizedBox(height: Space.xs),
                    Text(tr('One missed day barely moves strength.'), style: context.t.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        HabitGroup([h]),
        if (log != null && h.type != HabitType.yesNo && h.type != HabitType.avoid)
          Padding(
            padding: const EdgeInsets.only(top: Space.sm),
            child: Text(tr('Hold the row to enter an exact amount.'), style: context.t.caption, textAlign: TextAlign.center),
          ),
        if (suggestion != null) ...[
          const SizedBox(height: Space.md),
          Notice(
            trMsg(suggestion.reason),
            icon: LucideIcons.lightbulb,
            action: suggestion.target != null
                ? tr('Change target to {n}', {'n': amount(h, suggestion.target!)})
                : tr('Change to {n} times a week', {'n': suggestion.perWeek!}),
            onAction: () => ref.act('habit.update', {
              'id': id,
              'patch': {'target': ?suggestion.target, 'perWeek': ?suggestion.perWeek},
            }),
          ),
        ],
        SectionHeader(tr('Last 18 weeks')),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeatStrip(
                color: areaColor(context, h.color),
                semantic: tr('{n} days kept in the last 18 weeks', {
                  'n': days.where((d) => logs[d] != null && HabitEngine.counts(logs[d]!)).length,
                }),
                values: [
                  for (final d in days)
                    d.compareTo(today) > 0
                        ? null
                        : switch (logs[d]) {
                            LogLevel.normal => 1,
                            LogLevel.minimum => 0.55,
                            LogLevel.partial => 0.25,
                            _ => 0,
                          },
                ],
              ),
              const SizedBox(height: Space.sm),
              Text(tr('Full colour: target reached. Lighter: minimum or part of it.'), style: context.t.caption),
            ],
          ),
        ),
        SectionHeader(tr('Correct a day')),
        RowGroup(
          children: [
            for (var i = 1; i <= 3; i++)
              if (Day.add(today, -i) case final d when d.compareTo(h.startDay) >= 0 || i == 1)
                ListRow(
                  leading: CheckCircle(
                    done: logs[d] != null && HabitEngine.counts(logs[d]!),
                    label: dayName(d, today),
                    onTap: () =>
                        ref.act(logs[d] != null && HabitEngine.counts(logs[d]!) ? 'habit.clear' : 'habit.log', {'id': id, 'day': d}),
                  ),
                  title: i == 1 ? dayName(d, today) : dayShort(d),
                ),
          ],
        ),
      ],
    );
  }
}
