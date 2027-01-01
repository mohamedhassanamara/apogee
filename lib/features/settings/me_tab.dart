import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/mission_service.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/tutorials.gen.dart';
import '../../domain/time/day.dart';
import '../../server/mission_server.dart';

class MeTab extends ConsumerWidget {
  const MeTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sleep = ref.watch(sleepStatsProvider).value, learned = ref.watch(settingsProvider).strings('learned');
    final lessons = tutorials.where((t) => t.phone).toList();
    Widget row(IconData i, String t, String path, [String? d]) =>
        ListRow(icon: i, title: t, detail: d, chevron: true, onTap: () => context.push(path));
    return AppPage(
      back: false,
      title: tr('Me'),
      children: [
        const _MissionCard(),
        const SizedBox(height: Space.md),
        RowGroup(
          children: [
            row(
              LucideIcons.graduationCap,
              tr('Learn'),
              '/learn',
              tr('{done} of {total} practices done', {
                'done': lessons.where((t) => learned.contains(t.id)).length,
                'total': lessons.length,
              }),
            ),
          ],
        ),
        SectionHeader(tr('Life')),
        RowGroup(
          children: [
            row(
              LucideIcons.moon,
              tr('Sleep'),
              '/sleep',
              sleep == null ? tr('Plan, alarm and nights') : tr('{time} on average', {'time': durationText(sleep.averageMin)}),
            ),
            row(LucideIcons.bookOpen, tr('Reading'), '/books', tr('Library, pace and notes')),
            row(LucideIcons.dumbbell, tr('Sport'), '/sport', tr('Workouts and weekly target')),
            row(LucideIcons.smartphone, tr('Screen time'), '/screentime', tr('Social media limits, blocks and time won back')),
            row(LucideIcons.briefcase, tr('Work'), '/work', tr('Sessions, hours and shutdown')),
          ],
        ),
        SectionHeader(tr('Look back')),
        RowGroup(
          children: [
            row(LucideIcons.notebookPen, tr('Weekly review'), '/review', tr('Five minutes for the week')),
            row(LucideIcons.chartLine, tr('Insights'), '/insights', tr('What your days have in common')),
          ],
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
