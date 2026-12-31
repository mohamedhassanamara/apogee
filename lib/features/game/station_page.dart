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
import '../../domain/time/day.dart';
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

/// The one quest worth showing: it has to help with something that is already planned.
Quest? frontQuest(List<Quest> quests) {
  const helpful = ['priorities', 'oneTask', 'focus', 'focusShort', 'habitOne', 'habits', 'routine', 'reading', 'workout', 'oldTask'];
  int rank(Quest q) => helpful.contains(q.template) ? helpful.indexOf(q.template) : 50 + (q.kind == QuestKind.daily ? 0 : 1);
  final open = quests.where((q) => q.kind != QuestKind.boss && q.status == QuestStatus.active).toList()
    ..sort((a, b) => rank(a).compareTo(rank(b)));
  return open.firstOrNull;
}

/// The game, in one place. Parts of it arrive when they first mean something.
class StationPage extends ConsumerWidget {
  const StationPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stationProvider).value, shop = ref.watch(shopProvider).value ?? const <ShopItem>[];
    if (s == null) return const Scaffold();
    final today = ref.watch(todayProvider), first = ref.watch(settingsProvider).text('firstDay') ?? today;
    final boss = Day.diff(first, today) < 7 ? null : s.quests.where((q) => q.kind == QuestKind.boss).firstOrNull;
    final quest = frontQuest(s.quests);
    final done = ref.watch(achievementsProvider).value?.where((a) => a.unlockedDay != null).length ?? 0;
    final rooms = s.modules.any((m) => Economy.moduleLevel(m.points) > 1);
    final mood = ref.watch(junoSaysProvider)?.topic.mood ?? JunoMood.idle;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.xxxl),
        children: [
          Stack(
            children: [
              Column(
                children: [
                  ColoredBox(
                    color: context.c.skyTop,
                    child: SizedBox(height: MediaQuery.paddingOf(context).top + 60, width: double.infinity),
                  ),
                  StationScene(
                    modules: sceneOf(s, decorInUse(shop)),
                    altitude: s.altitude,
                    decorations: decorInUse(shop),
                    semantic: (m) => tr('{name}, level {n}', {'name': trMsg(World.modules[m.key]!), 'n': m.level}),
                    onModule: (k) => _module(context, ref, k),
                  ),
                ],
              ),
              PositionedDirectional(
                top: MediaQuery.paddingOf(context).top + Space.xs,
                start: Space.sm,
                end: Space.lg,
                child: Row(
                  children: [
                    const AppBackButton(),
                    Expanded(child: Text(tr('Your station'), style: context.t.section)),
                  ],
                ),
              ),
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
                Text(tr('It grows and rises with what you finish.'), style: context.t.secondary, textAlign: TextAlign.center),
                const JunoCard(),
                const SizedBox(height: Space.lg),
                _LevelCard(s),
                if (quest != null) ...[
                  SectionHeader(tr('Your quest')),
                  Anchor('station.quest', child: RowGroup(children: [QuestRow(quest)])),
                ],
                if (boss != null) ...[const SizedBox(height: Space.md), BossCard(boss)],
                if (s.coins > 0 || done > 0 || rooms) ...[
                  const SizedBox(height: Space.xl),
                  RowGroup(
                    children: [
                      if (s.coins > 0)
                        ListRow(
                          icon: LucideIcons.shoppingBag,
                          title: tr('Shop'),
                          detail: tr('Decorations, colours and your own treats'),
                          chevron: true,
                          onTap: () => context.push('/shop'),
                        ),
                      if (done > 0)
                        ListRow(
                          icon: LucideIcons.medal,
                          title: tr('Achievements'),
                          detail: tr('{n} of {total}', {'n': done, 'total': ref.watch(achievementsProvider).value!.length}),
                          chevron: true,
                          onTap: () => context.push('/achievements'),
                        ),
                      if (rooms)
                        ListRow(
                          icon: LucideIcons.move,
                          title: tr('Arrange the station'),
                          chevron: true,
                          onTap: () => context.push('/arrange'),
                        ),
                    ],
                  ),
                ],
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
      ModuleKey.library => (tr('Open reading'), () => router.push('/books')),
      ModuleKey.workDeck => (tr('Open work tracking'), () => router.push('/work')),
      ModuleKey.focusDome => (tr('Start a session'), () => router.push('/focus')),
      ModuleKey.commsTower => (tr('Open social media limits'), () => router.push('/screentime')),
      ModuleKey.greenhouse => (tr('Open habits'), () => router.push('/habits')),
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

class _LevelCard extends StatelessWidget {
  const _LevelCard(this.s);
  final StationView s;
  @override
  Widget build(BuildContext context) {
    final t = context.t, from = Economy.levelThreshold(s.level), to = Economy.levelThreshold(s.level + 1);
    return AppCard(
      child: Row(
        children: [
          Art(badgeArt, size: 72, level: s.rank.rank + 1),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('Level {n}', {'n': s.level}), style: t.section),
                const SizedBox(height: Space.sm),
                ProgressLine(value: (s.xp - from) / (to - from), label: tr('Progress to the next level')),
                const SizedBox(height: Space.sm),
                Text(tr('{n} XP to the next level', {'n': grouped(to - s.xp.clamp(from, to))}), style: t.secondary),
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
