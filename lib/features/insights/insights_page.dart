import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/read/views.dart';
import '../../domain/entities/entities.dart';
import '../../domain/insights/facts.dart';
import '../../domain/insights/insights.dart';
import '../../domain/time/day.dart';

const _sources = ['task', 'habitLog', 'focusSession', 'sleepLog', 'checkIn', 'readingSession', 'workout', 'workSession', 'screenSample'];

final factsProvider = FutureProvider.autoDispose((ref) {
  ref
    ..watchTypes(_sources)
    ..watch(todayProvider);
  return ref.watch(viewsProvider).facts();
});
final _seriesProvider = FutureProvider.autoDispose((ref) {
  ref.watchTypes(_sources);
  final today = ref.watch(todayProvider);
  return ref.watch(viewsProvider).series(Day.add(Day.weekStart(today), -77), today);
});
final _reviewsProvider = FutureProvider.autoDispose(
  (ref) => ref.listOf<Review>('review', where: 'completed_at IS NOT NULL', order: 'week_start DESC'),
);

String _num(double v) => plain((v * 10).round() / 10);

/// Says "on days with", never "because of".
String factText(Fact f, {required double sleepHours}) {
  final when = switch (f.when) {
    FactWhen.slept => tr('on days with {h}+ hours of sleep', {'h': plain(sleepHours)}),
    FactWhen.workout => tr('on days with a workout'),
    FactWhen.reading => tr('on days with reading'),
    FactWhen.lessSocial => tr('on days with less social media than usual'),
  };
  final more = f.c.ratio >= 1, x = {'x': _num(f.c.ratio), 'when': when}, p = {'p': ((1 - f.c.ratio) * 100).round(), 'when': when};
  return switch (f.measure) {
    'priorities' => more ? tr('You complete {x}× more chosen tasks {when}.', x) : tr('You complete {p}% fewer chosen tasks {when}.', p),
    'focus' => more ? tr('You work {x}× longer in sessions {when}.', x) : tr('You work {p}% less in sessions {when}.', p),
    'habits' => more ? tr('You keep {x}× more habits {when}.', x) : tr('You keep {p}% fewer habits {when}.', p),
    _ => more ? tr('Your morning energy is {x}× higher {when}.', x) : tr('Your morning energy is {p}% lower {when}.', p),
  };
}

class InsightsPage extends ConsumerStatefulWidget {
  const InsightsPage({super.key});
  @override
  ConsumerState<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends ConsumerState<InsightsPage> {
  String measure = 'priorities';

  /// Measured things are averaged over the days they were measured, activities are added up.
  static const _means = {'sleep', 'energy', 'social'};

  @override
  Widget build(BuildContext context) {
    final f = ref.watch(factsProvider).value, s = ref.watch(_seriesProvider).value, today = ref.watch(todayProvider);
    final reviews = ref.watch(_reviewsProvider).value ?? const <Review>[];
    final hours = ref.watch(settingsProvider).text('ageBand') == 'teen' ? 8.0 : 7.0;
    return AppPage(
      title: tr('Insights'),
      subtitle: tr('Only your own days, and always with the number of days behind it.'),
      children: [
        if (f == null)
          const Skeleton(height: 160)
        else if (f.days < Honesty.minDays)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('{a} of {b} days collected', {'a': f.days, 'b': Honesty.minDays}), style: context.t.section),
                const SizedBox(height: Space.md),
                ProgressLine(value: f.days / Honesty.minDays, label: tr('Days collected')),
                const SizedBox(height: Space.md),
                Text(tr('With fewer days a pattern would only be a guess, so Apogee waits.'), style: context.t.secondary),
              ],
            ),
          )
        else if (f.facts.isEmpty)
          AppCard(
            child: Text(
              tr(
                'No clear differences yet. Sleep, workouts, reading and screen time are compared with what you get done, as soon as there are 5 days on each side.',
              ),
              style: context.t.secondary,
            ),
          )
        else ...[
          for (final x in f.facts.take(5))
            Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: _FactCard(x, factText(x, sleepHours: hours)),
            ),
          Text(tr('Linked with, not caused by. Many things change together.'), style: context.t.caption),
        ],
        SectionHeader(tr('Twelve weeks')),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final m in Views.measures.entries)
                if (m.key != 'xp')
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: Space.sm),
                    child: AppChip(trMsg(m.value), selected: measure == m.key, onTap: () => setState(() => measure = m.key)),
                  ),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        if (s != null) _trend(context, s[measure]!, today),
        if (reviews.isNotEmpty) ...[
          SectionHeader(tr('Past Weekly Resets')),
          RowGroup(
            children: [
              for (final r in reviews.take(12))
                ListRow(
                  icon: LucideIcons.notebookPen,
                  title: '${dayMini(r.weekStart)} – ${dayMini(Day.add(r.weekStart, 6))}',
                  detail: [r.change, r.wins, r.nextFocus].where((t) => t.isNotEmpty).firstOrNull?.replaceAll('\n', ', '),
                  chevron: true,
                  onTap: () => context.push('/review?week=${r.weekStart}'),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _trend(BuildContext context, Map<String, double> days, String today) {
    final first = Day.add(Day.weekStart(today), -77), mean = _means.contains(measure);
    final weeks = [
      for (var i = 0; i < 12; i++)
        () {
          final a = Day.add(first, i * 7), v = [for (var d = 0; d < 7; d++) ?days[Day.add(a, d)]];
          return (a, v.isEmpty ? 0.0 : v.reduce((x, y) => x + y) / (mean ? v.length : 1));
        }(),
    ];
    if (weeks.every((w) => w.$2 == 0)) {
      return AppCard(child: Text(tr('Nothing recorded here in the last twelve weeks.'), style: context.t.secondary));
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(mean ? tr('Average per measured day, by week') : tr('Total per week'), style: context.t.caption),
          const SizedBox(height: Space.md),
          BarChart(
            height: 130,
            format: _num,
            data: [
              for (final (i, w) in weeks.indexed)
                BarDatum(
                  i % 3 == 2 ? dayMini(w.$1) : '',
                  w.$2,
                  highlight: i == 11,
                  semantic: tr('Week of {day}: {v}', {'day': dayMini(w.$1), 'v': _num(w.$2)}),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard(this.f, this.text);
  final Fact f;
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = context.c, most = f.c.withMean > f.c.withoutMean ? f.c.withMean : f.c.withoutMean;
    String value(double v) => f.measure == 'focus' ? durationText(v.round()) : _num(v);
    Widget row(String label, double v, Color color) => Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: context.t.caption)),
              Text(tr('{v} a day', {'v': value(v)}), style: context.t.caption.copyWith(color: c.text)),
            ],
          ),
          const SizedBox(height: 4),
          ProgressLine(value: most == 0 ? 0 : v / most, color: color),
        ],
      ),
    );
    final withLabel = switch (f.when) {
      FactWhen.slept => tr('With enough sleep'),
      FactWhen.workout => tr('With a workout'),
      FactWhen.reading => tr('With reading'),
      FactWhen.lessSocial => tr('Less social media'),
    };
    String n(int days) => tr('{n, plural, one{# day} other{# days}}', {'n': days});
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: context.t.section),
          const SizedBox(height: Space.sm),
          row('$withLabel · ${n(f.c.withDays)}', f.c.withMean, c.primary),
          row('${tr('Other days')} · ${n(f.c.withoutDays)}', f.c.withoutMean, c.lineStrong),
        ],
      ),
    );
  }
}
