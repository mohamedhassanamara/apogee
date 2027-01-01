import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/read/views.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../../domain/goals/season.dart';
import '../season/season_page.dart';
import '../today/launch.dart';

final weekProvider = FutureProvider.autoDispose.family<WeekView, String>((ref, week) {
  ref.watchTypes(['task', 'habitLog', 'focusSession', 'review', 'goal', 'milestone', 'readingSession', 'workout', 'workSession']);
  return ref.watch(viewsProvider).week(week);
});

/// From Friday on the current week is reviewed, before that the last one, if the app was used in it.
String weekToReview(String today, String? firstDay) {
  final week = Day.weekStart(today), last = Day.add(week, -7);
  if (Day.weekday(today) >= 5 || (firstDay ?? today).compareTo(Day.add(last, 6)) > 0) return week;
  return last;
}

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key, this.week});
  final String? week;
  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  late final week = Day.weekStart(widget.week ?? weekToReview(ref.read(todayProvider), ref.read(settingsProvider).text('firstDay')));
  int step = 0;
  bool filled = false;
  final wins = TextEditingController(), misses = TextEditingController(), change = TextEditingController(), next = TextEditingController();

  @override
  void dispose() {
    for (final c in [wins, misses, change, next]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<bool> _save({required bool done}) async =>
      await ref.act('review.save', {
        'weekStart': week,
        'wins': wins.text.trim(),
        'misses': misses.text.trim(),
        'change': change.text.trim(),
        'nextFocus': next.text.trim(),
        'complete': done,
      }, !done) !=
      null;

  Future<void> _next() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final router = GoRouter.of(context), last = step == 4;
    // Every step is kept, so a phone call in between costs nothing.
    if (step > 0 && !await _save(done: last)) return;
    if (last) return router.pop();
    if (mounted) setState(() => step++);
  }

  @override
  Widget build(BuildContext context) {
    final v = ref.watch(weekProvider(week)).value;
    if (v != null && !filled) {
      filled = true;
      final r = v.review;
      if (r != null) {
        wins.text = r.wins;
        misses.text = r.misses;
        change.text = r.change;
        next.text = r.nextFocus;
      }
    }
    Widget write(TextEditingController c, String label, String hint, [List<String> ideas = const []]) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppField(controller: c, label: label, hint: hint, minLines: 4, maxLines: 10, maxLength: 2000, onChanged: (_) => setState(() {})),
        if (ideas.isNotEmpty) ...[
          const SizedBox(height: Space.lg),
          Text(tr('Tap to add'), style: context.t.caption),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final i in ideas)
                if (!c.text.contains(i))
                  AppChip(
                    i,
                    icon: LucideIcons.plus,
                    onTap: () => setState(() => c.text = c.text.trim().isEmpty ? i : '${c.text.trimRight()}\n$i'),
                  ),
            ],
          ),
        ],
      ],
    );
    final (String title, String subtitle, Widget child) = switch (step) {
      0 => (
        tr('Your week'),
        '${dayMini(week)} – ${dayMini(Day.add(week, 6))}',
        v == null ? const Skeleton(height: 280) : _Numbers(v, week),
      ),
      1 => (tr('What went well?'), tr('Small things count.'), write(wins, tr('Wins'), tr('I am glad that…'), v?.wins ?? const [])),
      2 => (
        tr('What did not work?'),
        tr('This is information, not a verdict.'),
        write(misses, tr('Misses'), tr('It was hard to…'), [
          tr('Too many plans'),
          tr('Too little sleep'),
          tr('Unexpected things'),
          tr('No clear start'),
        ]),
      ),
      3 => (
        tr('One thing to change'),
        tr('Only one, and small enough to start on Monday.'),
        write(change, tr('I will try'), tr('For example: phone in the kitchen after 21:00')),
      ),
      _ => (
        tr('Focus for next week'),
        tr('If only one thing moves forward, what should it be?'),
        write(
          next,
          tr('Next week is about'),
          tr('One sentence is enough'),
          [
            for (final g in ref.watch(goalsProvider).value ?? const <GoalView>[])
              if (g.goal.status == GoalStatus.active) g.goal.title,
          ].take(4).toList(),
        ),
      ),
    };
    return RitualPage(
      step: step,
      steps: 5,
      title: title,
      subtitle: subtitle,
      onBack: () => step == 0 ? context.pop() : setState(() => step--),
      actions: [AppButton(step == 4 ? tr('Finish review') : tr('Continue'), onTap: v == null ? null : _next)],
      child: child,
    );
  }
}

class _Numbers extends ConsumerWidget {
  const _Numbers(this.v, this.week);
  final WeekView v;
  final String week;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = ref.watch(areaMapProvider), season = ref.watch(seasonProvider).value;
    final n = season == null ? 0 : SeasonEngine.weekOf(season.season, week), score = season?.scores[n];
    String mins(num m) => durationText(m.round());
    String? compare(String k, String Function(num) f) => v.before == null ? null : tr('{v} the week before', {'v': f(v.before![k]!)});
    final tiles = [
      StatTile(icon: LucideIcons.check, label: tr('Tasks done'), value: v.sums['tasks']!, detail: compare('tasks', plain)),
      StatTile(icon: LucideIcons.repeat, label: tr('Habits kept'), value: v.sums['habits']!, detail: compare('habits', plain)),
      StatTile(icon: LucideIcons.timer, label: tr('Focus'), value: v.sums['focus']!, format: mins, detail: compare('focus', mins)),
      if (v.sleepHours != null)
        StatTile(icon: LucideIcons.moon, label: tr('Sleep per night'), value: v.sleepHours! * 60, format: mins)
      else
        StatTile(
          icon: LucideIcons.bookOpen,
          label: tr('Reading'),
          value: v.sums['reading']!,
          format: mins,
          detail: compare('reading', mins),
        ),
    ];
    final areas = v.areas.entries.where((e) => e.value >= 1).toList()..sort((a, b) => b.value.compareTo(a.value));
    final most = areas.isEmpty ? 1.0 : areas.first.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final i in [0, 2]) ...[
          if (i > 0) const SizedBox(height: Space.md),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: AppCard(child: tiles[i])),
                const SizedBox(width: Space.md),
                Expanded(child: AppCard(child: tiles[i + 1])),
              ],
            ),
          ),
        ],
        if (score != null && score.planned > 0) ...[
          const SizedBox(height: Space.md),
          Notice(
            tr('Season, week {n}: {score}, {p}%.', {'n': n, 'score': scoreText(score), 'p': (score.share! * 100).round()}),
            tone: score.strong ? NoticeTone.success : NoticeTone.calm,
            icon: score.strong ? LucideIcons.star : LucideIcons.orbit,
          ),
        ],
        if (v.reclaimedMin >= 1) ...[
          const SizedBox(height: Space.md),
          Notice(
            tr('≈ {time} won back from social media, compared with your first week.', {'time': mins(v.reclaimedMin)}),
            tone: NoticeTone.success,
            icon: LucideIcons.hourglass,
          ),
        ],
        SectionHeader(tr('Time by area')),
        if (areas.isEmpty)
          AppCard(child: Text(tr('Focus sessions, reading, workouts and work show up here.'), style: context.t.secondary))
        else
          AppCard(
            child: Column(
              children: [
                for (final (i, e) in areas.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : Space.md),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(names[e.key]?.name ?? tr('Without an area'), style: context.t.label)),
                            Text(mins(e.value), style: context.t.secondary),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ProgressLine(
                          value: e.value / most,
                          color: names[e.key] == null ? context.c.lineStrong : areaColor(context, names[e.key]!.color),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
