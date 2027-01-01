import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/read/views.dart';
import '../../domain/content/juno.dart';
import '../../domain/content/world.dart';
import '../../domain/entities/entities.dart';
import '../../domain/game/economy.dart';
import '../../domain/game/streak.dart';
import '../../domain/time/day.dart';
import '../season/season_page.dart';
import '../tasks/plan_tab.dart';
import 'art.dart';
import 'art.gen.dart';
import 'juno.dart';
import 'station_scene.dart';

Set<String> decorInUse(List<ShopItem> shop) => {
  for (final i in shop)
    if (i.kind == ShopKind.decoration && i.equipped) i.key,
};

List<SceneModule> sceneOf(StationView s, Set<String> inUse) => [
  for (final m in s.modules)
    SceneModule(m.key, m.slot, Economy.moduleLevel(m.points), dim: s.isDim(m), decorations: m.decorations.where(inUse.contains).toList()),
];

String questTitle(Quest q) => tr(q.title, q.args?.cast<String, Object>());

class StationTab extends ConsumerWidget {
  const StationTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stationProvider).value, shop = ref.watch(shopProvider).value ?? const <ShopItem>[];
    if (s == null) return const Scaffold();
    final boss = s.quests.where((q) => q.kind == QuestKind.boss).firstOrNull;
    final daily = s.quests.where((q) => q.kind == QuestKind.daily).toList(), weekly = s.quests.where((q) => q.kind == QuestKind.weekly);
    final back = s.quests.where((q) => q.kind == QuestKind.comeback);
    final done = ref.watch(achievementsProvider).value?.where((a) => a.unlockedDay != null).length;
    final mood = ref.watch(junoSaysProvider)?.topic.mood ?? JunoMood.idle;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          Stack(
            children: [
              Column(
                children: [
                  ColoredBox(
                    color: context.c.skyTop,
                    child: SizedBox(height: MediaQuery.paddingOf(context).top + 84, width: double.infinity),
                  ),
                  Anchor(
                    'station.scene',
                    child: StationScene(
                      modules: sceneOf(s, decorInUse(shop)),
                      altitude: s.altitude,
                      decorations: decorInUse(shop),
                      semantic: (m) => tr('{name}, level {n}', {'name': trMsg(World.modules[m.key]!), 'n': m.level}),
                      onModule: (k) => _module(context, ref, k),
                    ),
                  ),
                ],
              ),
              Positioned(top: MediaQuery.paddingOf(context).top + Space.sm, left: Space.lg + 4, right: Space.lg, child: _Head(s)),
              PositionedDirectional(
                end: Space.lg,
                bottom: Space.sm,
                child: Pressable(semanticLabel: tr('Juno'), onTap: () => junoSheet(context), child: JunoFigure(mood, size: 66)),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Anchor('station.streak', child: _StreakCard(s.streak)),
                const SizedBox(height: Space.md),
                _RankCard(s),
                const SizedBox(height: Space.md),
                const SeasonCard(),
                if (boss != null) ...[const SizedBox(height: Space.md), BossCard(boss)],
                if (daily.isNotEmpty || weekly.isNotEmpty || back.isNotEmpty) ...[
                  SectionHeader(tr('Quests')),
                  Anchor(
                    'station.quests',
                    child: RowGroup(
                      children: [
                        for (final q in back) QuestRow(q),
                        for (final q in daily) QuestRow(q),
                        for (final q in weekly) QuestRow(q),
                      ],
                    ),
                  ),
                ],
                const IdentityCard(),
                SectionHeader(tr('More')),
                RowGroup(
                  children: [
                    ListRow(
                      icon: LucideIcons.shoppingBag,
                      title: tr('Shop and rewards'),
                      detail: tr('Themes, decorations and your own treats'),
                      chevron: true,
                      onTap: () => context.push('/shop'),
                    ),
                    ListRow(
                      icon: LucideIcons.medal,
                      title: tr('Achievements'),
                      detail: done == null
                          ? null
                          : tr('{n} of {total}', {'n': done, 'total': ref.watch(achievementsProvider).value!.length}),
                      chevron: true,
                      onTap: () => context.push('/achievements'),
                    ),
                    ListRow(
                      icon: LucideIcons.move,
                      title: tr('Arrange the station'),
                      detail: tr('Swap modules and place decorations'),
                      chevron: true,
                      onTap: () => context.push('/arrange'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _module(BuildContext context, WidgetRef ref, ModuleKey key) {
    final router = GoRouter.of(context);
    final s = ref.read(stationProvider).value!, m = s.modules.firstWhere((x) => x.key == key), level = Economy.moduleLevel(m.points);
    final next = level < Economy.moduleLevels.length ? Economy.moduleLevels[level] : null, from = Economy.moduleLevels[level - 1];
    final (label, go) = switch (key) {
      ModuleKey.sleepPod => (tr('Open sleep'), () => router.push('/sleep')),
      ModuleKey.gymBay => (tr('Open sport'), () => router.push('/sport')),
      ModuleKey.library => (tr('Open library'), () => router.push('/books')),
      ModuleKey.workDeck => (tr('Open work'), () => router.push('/work')),
      ModuleKey.focusDome => (tr('Start focus'), () => router.go('/focus')),
      ModuleKey.commsTower => (tr('Open screen time'), () => router.push('/screentime')),
      ModuleKey.greenhouse => (
        tr('Open habits'),
        () {
          ref.read(planSectionProvider.notifier).go(PlanSection.habits);
          router.go('/plan');
        },
      ),
    };
    showAppSheet<void>(
      context,
      title: trMsg(World.modules[key]!),
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: Space.lg),
              child: Art(modulesArt[key.name]!, size: 170, level: level, dim: s.isDim(m), live: true),
            ),
          ),
          const SizedBox(height: Space.md),
          Row(
            children: [
              Expanded(child: Text(tr('Level {n} of 5', {'n': level}), style: sheet.t.bodyStrong)),
              if (next != null)
                Text(tr('{n}% to the next level', {'n': ((m.points - from) / (next - from) * 100).floor()}), style: sheet.t.secondary),
            ],
          ),
          const SizedBox(height: Space.sm),
          ProgressLine(value: next == null ? 1 : (m.points - from) / (next - from), label: tr('Progress to the next level')),
          const SizedBox(height: Space.md),
          Text(trMsg(World.moduleHints[key]!), style: sheet.t.secondary),
          if (s.isDim(m)) ...[
            const SizedBox(height: Space.md),
            Notice(tr('The lights are low after a quiet week. One small thing turns them on again.'), icon: LucideIcons.lightbulb),
          ],
          const SizedBox(height: Space.lg),
          AppButton(
            label,
            expand: true,
            onTap: () {
              Navigator.pop(sheet);
              go();
            },
          ),
        ],
      ),
    );
  }
}

class CoinChip extends StatelessWidget {
  const CoinChip(this.coins, {super.key, this.onTap});
  final int coins;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      semanticLabel: tr('{n, plural, one{# coin} other{# coins}}', {'n': coins}),
      excludeChildSemantics: true,
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.pill)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.circleDollarSign, size: 19, color: c.warningText),
            const SizedBox(width: 6),
            AnimatedNumber(coins, style: context.t.number(17)),
          ],
        ),
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.s);
  final StationView s;
  @override
  Widget build(BuildContext context) {
    final next = Economy.nextMilestone(s.altitude);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(trMsg(World.altitude), style: context.t.label.copyWith(color: context.c.textMuted)),
                AnimatedNumber(s.altitude, style: context.t.number(46)),
                const SizedBox(height: 4),
                Text(
                  next == null
                      ? tr('The highest orbit there is')
                      : (s.altitude < s.highest
                            ? tr('{n} to your next marker, highest {h}', {'n': next - s.altitude, 'h': s.highest})
                            : tr('{n} to your next marker', {'n': next - s.altitude})),
                  style: context.t.secondary,
                ),
              ],
            ),
          ),
        ),
        CoinChip(s.coins, onTap: () => context.push('/shop')),
      ],
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard(this.k);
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
                Expanded(child: Text(tr('Streak repair'), style: t.label)),
                Text(tr('{n} of {total} days', {'n': k.comebackDone, 'total': Economy.comebackDays}), style: t.secondary),
              ],
            ),
            const SizedBox(height: Space.sm),
            ProgressLine(value: k.comebackDone / Economy.comebackDays, color: c.calm, label: tr('Streak repair')),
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

class _RankCard extends StatelessWidget {
  const _RankCard(this.s);
  final StationView s;
  @override
  Widget build(BuildContext context) {
    final r = s.rank, t = context.t, from = Economy.levelThreshold(s.level), to = Economy.levelThreshold(s.level + 1);
    return AppCard(
      child: Row(
        children: [
          Art(badgeArt, size: 84, level: r.rank + 1),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${trMsg(World.ranks[r.rank])} ${const ['I', 'II', 'III'][r.division - 1]}', style: t.section),
                const SizedBox(height: Space.sm),
                ProgressLine(value: r.progress(s.xp), label: tr('Progress to the next division')),
                const SizedBox(height: Space.sm),
                Text(
                  r.to == null ? tr('Highest rank reached') : tr('{n} XP to the next division', {'n': grouped(r.to! - s.xp)}),
                  style: t.secondary,
                ),
                Text(tr('Level {n}, {left} XP to go', {'n': s.level, 'left': grouped(to - s.xp.clamp(from, to))}), style: t.secondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The weekly boss. Its strength fades with what the user really did.
class BossCard extends StatelessWidget {
  const BossCard(this.q, {super.key});
  final Quest q;
  @override
  Widget build(BuildContext context) {
    final t = context.t,
        drift = q.template == 'drift',
        left = (1 - q.progress / q.target).clamp(0.0, 1.0),
        gone = q.status == QuestStatus.done;
    return AppCard(
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: gone
                ? const Center(child: JunoFigure(JunoMood.celebrating, size: 68))
                : Art(drift ? driftArt : backlogArt, size: 74, box: const Size(140, 100), level: (left * 5).ceil().clamp(1, 5), live: true),
          ),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(trMsg(drift ? World.drift : World.backlog), style: t.section),
                const SizedBox(height: Space.sm),
                ProgressLine(value: left, color: context.c.area6, label: tr('Strength left')),
                const SizedBox(height: Space.sm),
                Text(switch ((gone, drift)) {
                  (true, _) => tr('Gone for this week. Well done.'),
                  (_, true) => tr('{time} reclaimed, {left} to go', {
                    'time': durationText(q.progress.round()),
                    'left': durationText((q.target - q.progress).ceil()),
                  }),
                  _ => tr('{n} of {total} old tasks cleared', {'n': q.progress.round(), 'total': q.target.round()}),
                }, style: t.secondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuestRow extends StatelessWidget {
  const QuestRow(this.q, {super.key});
  final Quest q;
  @override
  Widget build(BuildContext context) {
    final done = q.status == QuestStatus.done, c = context.c;
    return ListRow(
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(end: Space.md),
        child: ProgressRing(
          value: q.progress / q.target,
          size: 34,
          stroke: 4,
          color: done ? c.success : c.primary,
          child: Swap(
            child: done
                ? Icon(LucideIcons.check, key: const ValueKey(1), size: 16, color: c.successText)
                : const SizedBox(key: ValueKey(0)),
          ),
        ),
      ),
      title: questTitle(q),
      detail: q.kind == QuestKind.weekly
          ? tr('This week · {a} of {b}', {'a': plain(q.progress.clamp(0, q.target)), 'b': plain(q.target)})
          : (q.target > 1 ? tr('{a} of {b}', {'a': plain(q.progress.clamp(0, q.target)), 'b': plain(q.target)}) : tr('Today')),
      trailing: Text(tr('+{n} XP', {'n': q.xp}), style: context.t.label.copyWith(color: done ? c.successText : c.textMuted)),
    );
  }
}
