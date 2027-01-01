import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/read/seasons.dart';
import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import '../../domain/goals/season.dart';
import '../../domain/time/day.dart';
import 'season_map.dart';

final seasonProvider = FutureProvider<SeasonView?>((ref) {
  ref.watchTypes(['season', 'task', 'habit', 'habitLog', 'project']);
  return SeasonView.active(ref.watch(appProvider).store, ref.watch(todayProvider));
});
final pastSeasonsProvider = FutureProvider((ref) => ref.listOf<Season>('season', where: "status <> 'active'", order: 'start_day DESC'));
final identitiesProvider = FutureProvider<List<IdentityVotes>>((ref) {
  ref.watchTypes(['habit', 'goal', 'task', 'habitLog', 'focusSession', 'project']);
  return IdentityVotes.all(ref.watch(appProvider).store, ref.watch(todayProvider));
});

String seasonLine(SeasonView v, String today) => v.week < 1
    ? tr('Starts on {day}', {'day': dayShort(v.season.startDay)})
    : v.week > SeasonEngine.weeks
    ? tr('Twelve weeks are over. Time to land it.')
    : tr('Week {a} of {b}', {'a': v.week, 'b': SeasonEngine.weeks});

String scoreText(WeekScore s) => s.planned == 0 ? tr('Nothing planned') : tr('{a} of {b} done', {'a': s.done, 'b': s.planned});

/// Twelve weeks for one to three goals.
class SeasonPage extends ConsumerWidget {
  const SeasonPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(seasonProvider), past = ref.watch(pastSeasonsProvider).value ?? const <Season>[];
    if (!s.hasValue) return AppPage(title: tr('Season'), children: const [Skeleton(height: 220)]);
    final v = s.value;
    return AppPage(
      title: v?.season.title ?? tr('Season'),
      subtitle: v == null ? tr('Twelve weeks, one to three goals') : seasonLine(v, ref.watch(todayProvider)),
      bottomPadding: Space.xxxl,
      actions: [if (v != null) AppIconButton(LucideIcons.ellipsis, label: tr('More'), onTap: () => _menu(context, ref, v.season))],
      children: [
        if (v == null) const _Start() else _Running(v),
        if (past.isNotEmpty) ...[
          SectionHeader(tr('Earlier seasons')),
          RowGroup(
            children: [
              for (final p in past)
                ListRow(
                  icon: p.status == SeasonStatus.done ? LucideIcons.flag : LucideIcons.pause,
                  title: p.title,
                  detail:
                      '${dayMini(p.startDay)} – ${dayMini(SeasonEngine.endDay(p))}  ·  ${p.status == SeasonStatus.done ? tr('{n, plural, one{# strong week} other{# strong weeks}}', {'n': SeasonEngine.strongWeeks(p)}) : tr('Ended early')}',
                ),
            ],
          ),
        ],
      ],
    );
  }

  static void _menu(BuildContext context, WidgetRef ref, Season s) {
    final app = ref.app;
    showAppSheet<void>(
      context,
      title: s.title,
      builder: (sheet) => RowGroup(
        children: [
          ListRow(
            icon: LucideIcons.pencil,
            title: tr('Change name or goals'),
            onTap: () {
              Navigator.pop(sheet);
              showAppSheet<void>(context, title: tr('Edit season'), builder: (_) => _SeasonForm(s));
            },
          ),
          ListRow(
            icon: LucideIcons.pause,
            title: tr('End it early'),
            detail: tr('Everything you earned stays. Your goals stay too.'),
            onTap: () {
              Navigator.pop(sheet);
              act(app, 'season.end', {'id': s.id});
            },
          ),
        ],
      ),
    );
  }
}

class _Running extends ConsumerWidget {
  const _Running(this.v);
  final SeasonView v;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = v.season, t = context.t, now = v.scores[v.week], over = v.week > SeasonEngine.weeks;
    final goals = (ref.watch(goalsProvider).value ?? const []).where((g) => s.goalIds.contains(g.goal.id)).toList();
    final left = SeasonEngine.strongNeeded - v.strong;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Anchor('season.map', child: SeasonMap(v)),
        const SizedBox(height: Space.md),
        if (over)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: AppButton(
              tr('Land the season'),
              icon: LucideIcons.flag,
              expand: true,
              onTap: () => ref.act('season.finish', {'id': s.id}, true),
            ),
          ),
        if (now != null)
          Anchor(
            'season.week',
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(tr('This week'), style: t.section)),
                      if (now.share != null)
                        AnimatedNumber((now.share! * 100).round(), style: t.number(28), format: (x) => '${x.round()}%'),
                    ],
                  ),
                  const SizedBox(height: Space.sm),
                  ProgressLine(value: now.share ?? 0, marker: SeasonEngine.strongShare, label: tr('This week')),
                  const SizedBox(height: Space.sm),
                  Text(
                    now.planned == 0
                        ? tr('Plan a task for one of the goals, or link a habit to it. Then the week has a score.')
                        : now.strong
                        ? tr('{score}. A strong week.', {'score': scoreText(now)})
                        : tr('{score}. From 80% on it is a strong week.', {'score': scoreText(now)}),
                    style: t.secondary,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: Space.md),
        Notice(
          left <= 0
              ? tr('The season beacon is yours when you land.')
              : tr('{n, plural, one{# more strong week} other{# more strong weeks}} and the season beacon shines on your station.', {
                  'n': left,
                }),
          icon: left <= 0 ? LucideIcons.sparkles : LucideIcons.star,
        ),
        SectionHeader(tr('Goals of this season')),
        RowGroup(
          children: [
            for (final g in goals)
              ListRow(
                icon: LucideIcons.flag,
                title: g.goal.title,
                detail: '${(g.pace.progress * 100).round()}%',
                chevron: true,
                onTap: () => context.push('/goal/${g.goal.id}'),
              ),
          ],
        ),
        if (v.week > 1) ...[
          SectionHeader(tr('Weekly score')),
          RowGroup(
            children: [
              for (var n = v.week.clamp(1, SeasonEngine.weeks + 1) - 1; n >= 1; n--)
                if (v.scores[n] case final x?)
                  ListRow(
                    icon: x.strong ? LucideIcons.star : LucideIcons.circle,
                    title: tr('Week {n}', {'n': n}),
                    detail: [
                      '${dayMini(SeasonEngine.weekStart(s, n))} – ${dayMini(SeasonEngine.weekEnd(s, n))}',
                      scoreText(x),
                      if (x.strong) tr('strong'),
                    ].join('  ·  '),
                  ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Start extends StatelessWidget {
  const _Start();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        tr(
          'A year is too long to feel. Choose one to three goals for the next twelve weeks. Every week gets a score from the tasks and habits of these goals.',
        ),
        style: context.t.body,
      ),
      const SizedBox(height: Space.sm),
      Text(
        tr('{n} strong weeks earn the season beacon for your station and {xp} XP.', {
          'n': SeasonEngine.strongNeeded,
          'xp': Economy.seasonXp,
        }),
        style: context.t.secondary,
      ),
      const SizedBox(height: Space.xl),
      const _SeasonForm(null),
    ],
  );
}

class _SeasonForm extends ConsumerStatefulWidget {
  const _SeasonForm(this.old);
  final Season? old;
  @override
  ConsumerState<_SeasonForm> createState() => _SeasonFormState();
}

class _SeasonFormState extends ConsumerState<_SeasonForm> {
  late final title = TextEditingController(text: widget.old?.title);
  late final ids = <String>[...?widget.old?.goalIds];
  late String start = Day.weekStart(ref.read(todayProvider));

  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final old = widget.old, nav = Navigator.of(context);
    final data = {'title': title.text.trim(), 'goalIds': ids};
    final r = old == null
        ? await ref.act('season.start', {...data, 'startDay': start})
        : await ref.act('season.update', {'id': old.id, ...data});
    if (r != null && old != null) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(goalsProvider).value ?? const [];
    final goals = all.where((g) => g.goal.status == GoalStatus.active).toList();
    if (goals.isEmpty) {
      return EmptyState(
        icon: LucideIcons.flag,
        title: tr('First a goal'),
        body: tr('A season needs at least one goal to fly to.'),
        action: tr('Set a goal'),
        onAction: () => context.push('/goal-edit'),
      );
    }
    ids.removeWhere((i) => !goals.any((g) => g.goal.id == i));
    final monday = Day.weekStart(ref.watch(todayProvider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Anchor(
          'season.goals',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('Which goals?'), style: context.t.label),
              const SizedBox(height: Space.sm),
              RowGroup(
                children: [
                  for (final g in goals)
                    ListRow(
                      leading: CheckCircle(done: ids.contains(g.goal.id), label: g.goal.title, onTap: () => _flip(g.goal.id)),
                      title: g.goal.title,
                      onTap: () => _flip(g.goal.id),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.lg),
        Anchor(
          'season.name',
          child: AppField(
            controller: title,
            label: tr('Name of the season'),
            hint: tr('Spring of running'),
            maxLength: 120,
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (widget.old == null) ...[
          const SizedBox(height: Space.lg),
          SegmentedTabs<String>(
            options: {monday: tr('Start this week'), Day.add(monday, 7): tr('Next Monday')},
            value: start,
            onChanged: (d) => setState(() => start = d),
          ),
        ],
        const SizedBox(height: Space.lg),
        Anchor(
          'season.start',
          child: AppButton(
            widget.old == null ? tr('Start the season') : tr('Save'),
            icon: widget.old == null ? LucideIcons.rocket : null,
            expand: true,
            onTap: title.text.trim().isEmpty || ids.isEmpty ? null : save,
          ),
        ),
      ],
    );
  }

  void _flip(String id) {
    if (!ids.contains(id) && ids.length >= SeasonEngine.maxGoals) return toast(tr('Three goals are the most for one season.'));
    Feedbacks.select();
    setState(() => ids.contains(id) ? ids.remove(id) : ids.add(id));
  }
}

/// The way into the season from the Station and the goals.
class SeasonCard extends ConsumerWidget {
  const SeasonCard({super.key, this.onlyWhenOver = false});

  /// On Today the card shows up once: when the twelve weeks are over.
  final bool onlyWhenOver;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(seasonProvider);
    if (!s.hasValue) return const SizedBox();
    final v = s.value, t = context.t;
    if (onlyWhenOver) {
      return Reveal(
        visible: v != null && v.week > SeasonEngine.weeks,
        child: const Padding(
          padding: EdgeInsets.only(top: Space.md),
          child: SeasonCard(),
        ),
      );
    }
    final now = v?.scores[v.week];
    return Anchor(
      'season.card',
      child: AppCard(
        onTap: () => context.push('/season'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(LucideIcons.orbit, size: 22, color: context.c.primaryText),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v?.season.title ?? tr('Start a 12-week season'), style: t.bodyStrong),
                      Text(
                        v == null
                            ? tr('One to three goals, a weekly score and a reward')
                            : [
                                seasonLine(v, ref.watch(todayProvider)),
                                if (v.strong > 0) tr('{n, plural, one{# strong week} other{# strong weeks}}', {'n': v.strong}),
                              ].join('  ·  '),
                        style: t.secondary,
                      ),
                    ],
                  ),
                ),
                Icon(LucideIcons.chevronRight, color: context.c.textFaint, size: 20),
              ],
            ),
            if (now != null && now.planned > 0) ...[
              const SizedBox(height: Space.md),
              ProgressLine(value: now.share!, marker: SeasonEngine.strongShare, label: tr('This week')),
              const SizedBox(height: Space.xs),
              Text(tr('This week: {score}', {'score': scoreText(now)}), style: t.caption),
            ],
          ],
        ),
      ),
    );
  }
}

/// Every kept habit and finished task is a vote for who somebody wants to be.
class IdentityCard extends ConsumerWidget {
  const IdentityCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.watch(identitiesProvider).value ?? const <IdentityVotes>[], t = context.t;
    if (l.isEmpty) return const SizedBox();
    final most = l.map((v) => v.week).fold(1, (a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(tr('Who you are becoming')),
        Anchor(
          'identity.card',
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, v) in l.indexed) ...[
                  if (i > 0) const SizedBox(height: Space.lg),
                  Text(v.name, style: t.bodyStrong),
                  const SizedBox(height: Space.xs),
                  ProgressLine(value: v.week / most, label: v.name),
                  const SizedBox(height: Space.xs),
                  Text(
                    tr('{n, plural, one{# vote} other{# votes}} this week, {total} in all', {'n': v.week, 'total': v.total}),
                    style: t.secondary,
                  ),
                ],
                const SizedBox(height: Space.md),
                Text(tr('Each kept habit, finished task and focus session is one vote.'), style: t.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
