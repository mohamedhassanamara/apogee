import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import '../../domain/game/streak.dart';
import '../../domain/time/day.dart';
import '../game/station_page.dart';
import '../game/station_scene.dart';
import '../today/today_tab.dart' show ProfileButton;

/// Chosen tasks that were finished, by day, for this week and the one before. The main measure of the app.
final importantDoneProvider = FutureProvider((ref) async {
  final from = Day.add(Day.weekStart(ref.watch(todayProvider)), -7);
  final l = await ref.listOf<Task>(
    'task',
    where: "status = 'done' AND focus_day IS NOT NULL AND completed_day >= ?",
    args: [from],
    order: 'completed_at DESC',
  );
  return l;
});
final _resetDoneProvider = FutureProvider((ref) async {
  final from = Day.add(ref.watch(todayProvider), -5);
  final l = await ref.listOf<Review>('review', where: 'completed_at IS NOT NULL', order: 'completed_at DESC');
  return l.isNotEmpty && l.first.completedAt! >= ref.watch(appProvider).clock.at(from, 0);
});

/// What was achieved, the weekly Reset, and the game. Never time spent in the app.
class ProgressTab extends ConsumerWidget {
  const ProgressTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider), week = Day.weekStart(today);
    final all = ref.watch(importantDoneProvider).value, station = ref.watch(stationProvider).value;
    final reset = ref.watch(_resetDoneProvider).value ?? true, full = ref.watch(settingsProvider).fullGame;
    if (all == null || station == null) return const Scaffold();
    final now = all.where((t) => t.completedDay!.compareTo(week) >= 0).toList(), before = all.length - now.length;
    return AppPage(
      back: false,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(header: true, child: Text(tr('Progress'), style: context.t.title)),
            ),
            const ProfileButton(),
          ],
        ),
        const SizedBox(height: Space.lg),
        Anchor(
          'progress.week',
          child: _WeekCard(now, before: before, week: week, today: today),
        ),
        const SizedBox(height: Space.md),
        StreakCard(station.streak),
        const SizedBox(height: Space.md),
        Anchor(
          'progress.reset',
          child: AppCard(
            color: reset ? null : context.c.calmSoft,
            onTap: () => context.push('/review'),
            child: Row(
              children: [
                Icon(LucideIcons.calendarCheck, color: context.c.calmText),
                const SizedBox(width: Space.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('Weekly Reset'), style: context.t.section),
                      Text(
                        reset
                            ? tr('Done for this week. You looked back and set up the next one.')
                            : tr('Ten minutes: look back, clear out, set up next week.'),
                        style: context.t.secondary,
                      ),
                    ],
                  ),
                ),
                Icon(LucideIcons.chevronRight, size: 18, color: context.c.textFaint),
              ],
            ),
          ),
        ),
        if (full) ...[const SizedBox(height: Space.md), const Anchor('progress.station', child: _StationCard())],
        const SizedBox(height: Space.md),
        AppButton(tr('See more insights'), kind: ButtonKind.ghost, onTap: () => context.push('/insights')),
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard(this.done, {required this.before, required this.week, required this.today});
  final List<Task> done;
  final int before;
  final String week, today;
  @override
  Widget build(BuildContext context) {
    final c = context.c, days = Day.range(week, Day.add(week, 6)).toList();
    final counts = [for (final d in days) done.where((t) => t.completedDay == d).length];
    return AppCard(
      padding: const EdgeInsets.all(Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              children: [
                AnimatedNumber(done.length, style: context.t.number(60).copyWith(color: c.primaryText)),
                const SizedBox(width: Space.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('{n, plural, one{important thing finished this week} other{important things finished this week}}', {
                          'n': done.length,
                        }),
                        style: context.t.section,
                      ),
                      Text(tr('From the 3 you choose each day.'), style: context.t.secondary),
                      if (done.length > before && before > 0)
                        Text(tr('{n} more than last week', {'n': done.length - before}), style: context.t.secondary),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.xl),
          Row(
            children: [
              for (final (i, d) in days.indexed)
                Expanded(
                  child: Semantics(
                    label: '${dayLong(d)}: ${counts[i]}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: counts[i] > 0 ? c.primarySoft : c.surfaceSunken,
                            border: d == today ? Border.all(color: c.primary, width: 2) : null,
                          ),
                          child: counts[i] == 0 ? null : Text('${counts[i]}', style: context.t.number(15).copyWith(color: c.primaryText)),
                        ),
                        const SizedBox(height: 6),
                        Text(weekdayLetter(Day.weekday(d)), style: context.t.caption),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StationCard extends ConsumerWidget {
  const _StationCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stationProvider).value!, shop = ref.watch(shopProvider).value ?? const <ShopItem>[];
    return AppCard(
      padding: EdgeInsets.zero,
      label: tr('Your station, level {n}', {'n': s.level}),
      onTap: () => context.push('/station'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.lg),
        child: Column(
          children: [
            SizedBox(
              height: 190,
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: 380,
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: StationScene(modules: sceneOf(s, decorInUse(shop)), altitude: s.altitude, decorations: decorInUse(shop)),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr('Your station'), style: context.t.section),
                        Text(tr('A small game. It grows when you finish things.'), style: context.t.secondary),
                      ],
                    ),
                  ),
                  Text(tr('Level {n}', {'n': s.level}), style: context.t.label.copyWith(color: context.c.textMuted)),
                  const SizedBox(width: Space.sm),
                  Icon(LucideIcons.chevronRight, size: 18, color: context.c.textFaint),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StreakCard extends StatelessWidget {
  const StreakCard(this.k, {super.key});
  final StreakState k;
  @override
  Widget build(BuildContext context) {
    final c = context.c, t = context.t;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: k.current > 0 ? c.primarySoft : c.surfaceSunken, shape: BoxShape.circle),
                child: Icon(LucideIcons.flame, color: k.current > 0 ? c.primaryText : c.textFaint, size: 24),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      k.current == 0
                          ? tr('Your next streak starts with one good day')
                          : tr('{n, plural, one{# day in a row} other{# days in a row}}', {'n': k.current}),
                      style: t.bodyStrong,
                    ),
                    if (k.longest > 0) Text(tr('Longest: {n, plural, one{# day} other{# days}}', {'n': k.longest}), style: t.secondary),
                  ],
                ),
              ),
              Semantics(
                label: tr('{n} of 2 shields', {'n': k.shields}),
                child: Row(
                  children: [
                    for (var i = 0; i < Economy.maxShields; i++)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 4),
                        child: Icon(
                          i < k.shields ? LucideIcons.shieldCheck : LucideIcons.shield,
                          color: i < k.shields ? c.calmText : c.textFaint.withValues(alpha: 0.55),
                          size: 26,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (k.comebackActive) ...[
            const SizedBox(height: Space.lg),
            Row(
              children: [
                Expanded(child: Text(tr('Getting your streak back'), style: t.label)),
                Text(tr('{n} of {total} days', {'n': k.comebackDone, 'total': Economy.comebackDays}), style: t.secondary),
              ],
            ),
            const SizedBox(height: Space.sm),
            ProgressLine(value: k.comebackDone / Economy.comebackDays, color: c.calm, label: tr('Getting your streak back')),
            const SizedBox(height: Space.sm),
            Text(
              tr('Three good days in a row bring back {n, plural, one{# day} other{# days}} of your last streak.', {'n': k.comebackReward}),
              style: t.secondary,
            ),
          ] else ...[
            const SizedBox(height: Space.md),
            Text(
              k.shields == Economy.maxShields
                  ? tr('Both shields are ready. Each one covers a missed day.')
                  : tr('{n, plural, one{# more good day earns} other{# more good days earn}} a shield. It covers a missed day.', {
                      'n': Economy.daysPerShield - k.shieldProgress,
                    }),
              style: t.secondary,
            ),
          ],
        ],
      ),
    );
  }
}
