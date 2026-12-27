import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../data/read/views.dart';
import '../../domain/game/quests.dart';

IconData metricIcon(Metric m) => switch (m) {
  Metric.tasks || Metric.oldTasks => LucideIcons.squareCheckBig,
  Metric.priorities => LucideIcons.star,
  Metric.habits || Metric.minimums || Metric.perfectDays => LucideIcons.sprout,
  Metric.routines || Metric.earlyRoutines => LucideIcons.listChecks,
  Metric.focusMin || Metric.focusDone => LucideIcons.timer,
  Metric.readingMin || Metric.pages || Metric.booksFinished || Metric.bookNotes => LucideIcons.bookOpen,
  Metric.workouts => LucideIcons.dumbbell,
  Metric.sleepOnPlan => LucideIcons.moon,
  Metric.reclaimedMin || Metric.onBudgetDays => LucideIcons.smartphone,
  Metric.longestStreak || Metric.comebacks => LucideIcons.flame,
  Metric.reviews => LucideIcons.compass,
  Metric.bossesDefeated => LucideIcons.swords,
  Metric.goalsDone || Metric.milestones => LucideIcons.flag,
  Metric.altitude => LucideIcons.rocket,
  _ => LucideIcons.medal,
};

class AchievementsPage extends ConsumerWidget {
  const AchievementsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(achievementsProvider).value ?? const <AchievementView>[];
    final have = all.where((a) => a.unlockedDay != null).toList()..sort((a, b) => b.unlockedDay!.compareTo(a.unlockedDay!));
    final open = all.where((a) => a.unlockedDay == null).toList()
      ..sort((a, b) => (b.secret ? -1 : b.progress).compareTo(a.secret ? -1 : a.progress));
    Widget row(AchievementView a) => _Row(a);
    return AppPage(
      title: tr('Achievements'),
      subtitle: tr('{n} of {total} reached', {'n': have.length, 'total': all.length}),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          sliver: SliverList.list(
            children: [
              if (have.isNotEmpty) ...[SectionHeader(tr('Reached'), top: 0), RowGroup(children: have.map(row).toList())],
              SectionHeader(tr('On the way'), top: have.isEmpty ? 0 : Space.xl),
              RowGroup(children: open.map(row).toList()),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.a);
  final AchievementView a;
  @override
  Widget build(BuildContext context) {
    final c = context.c, on = a.unlockedDay != null;
    return ListRow(
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(end: Space.md),
        child: ProgressRing(
          value: a.secret ? 0 : a.progress,
          size: 46,
          stroke: 4,
          color: on ? c.warning : c.calm,
          child: Icon(a.secret ? LucideIcons.lock : metricIcon(a.def.metric), size: 20, color: on ? c.warningText : c.textFaint),
        ),
      ),
      title: a.secret ? tr('Hidden achievement') : trMsg(a.def.title),
      detail: a.secret
          ? tr('You will know when you get there')
          : (on
                ? '${trMsg(a.def.detail)} · ${dayShort(a.unlockedDay!)}'
                : '${trMsg(a.def.detail)} · ${tr('{a} of {b}', {'a': grouped(a.value.floor()), 'b': grouped(a.def.threshold.toInt())})}'),
    );
  }
}
