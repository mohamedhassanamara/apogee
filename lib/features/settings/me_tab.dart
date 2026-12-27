import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/introduction.dart';
import '../../app/mission_service.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/time/day.dart';
import '../../server/mission_server.dart';

class MeTab extends ConsumerWidget {
  const MeTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sleep = ref.watch(sleepStatsProvider).value, open = ref.watch(openPartsProvider);
    Widget row(IconData i, String t, String path, [String? d]) =>
        ListRow(icon: i, title: t, detail: d, chevron: true, onTap: () => context.push(path));
    return AppPage(
      back: false,
      title: tr('Me'),
      children: [
        const _MissionCard(),
        SectionHeader(tr('Life')),
        RowGroup(
          children: [
            row(
              LucideIcons.moon,
              tr('Sleep'),
              '/sleep',
              sleep == null ? tr('Plan, alarm and nights') : tr('{time} on average', {'time': durationText(sleep.averageMin)}),
            ),
            if (open.contains('books')) row(LucideIcons.bookOpen, tr('Reading'), '/books', tr('Library, pace and notes')),
            if (open.contains('sport')) row(LucideIcons.dumbbell, tr('Sport'), '/sport', tr('Workouts and weekly target')),
            if (open.contains('screentime'))
              row(LucideIcons.smartphone, tr('Screen time'), '/screentime', tr('Budgets, blocks and time won back')),
            if (open.contains('work')) row(LucideIcons.briefcase, tr('Work'), '/work', tr('Sessions, hours and shutdown')),
          ],
        ),
        if (open.contains('review') || open.contains('insights')) ...[
          SectionHeader(tr('Look back')),
          RowGroup(
            children: [
              if (open.contains('review')) row(LucideIcons.notebookPen, tr('Weekly review'), '/review', tr('Five minutes for the week')),
              if (open.contains('insights')) row(LucideIcons.chartLine, tr('Insights'), '/insights', tr('What your days have in common')),
            ],
          ),
        ],
        Reveal(
          visible: !const {'books', 'sport', 'screentime', 'work', 'review', 'insights'}.every(open.contains),
          child: Padding(
            padding: const EdgeInsets.only(top: Space.md),
            child: RowGroup(
              children: [
                SwitchRow(
                  icon: LucideIcons.layoutGrid,
                  title: tr('Show everything now'),
                  detail: tr('Otherwise a new part arrives every day or two'),
                  value: false,
                  onChanged: (_) => ref.set('showEverything', true),
                ),
              ],
            ),
          ),
        ),
        SectionHeader(tr('App')),
        RowGroup(
          children: [
            row(LucideIcons.settings, tr('Settings'), '/settings'),
            row(LucideIcons.bell, tr('Reminders'), '/notifications'),
            row(LucideIcons.zap, tr('Automations'), '/automations'),
            row(LucideIcons.shieldCheck, tr('Privacy and data'), '/data'),
            row(LucideIcons.archive, tr('Archive'), '/archive'),
            if (kDebugMode) row(LucideIcons.wrench, 'Developer', '/dev'),
          ],
        ),
      ],
    );
  }
}

class _MissionCard extends ConsumerWidget {
  const _MissionCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(missionProvider), on = m.status == MissionStatus.on, c = context.c;
    return AppCard(
      color: c.primarySoft,
      onTap: () => context.push('/mission'),
      child: Row(
        children: [
          IconBadge(LucideIcons.monitorUp, color: c.primaryText, size: 46),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('Mission Control'), style: context.t.section),
                const SizedBox(height: 2),
                Text(on ? (m.url ?? tr('No network')) : tr('Open your workspace on a laptop'), style: context.t.secondary),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, size: 18, color: c.primaryText),
        ],
      ),
    );
  }
}
