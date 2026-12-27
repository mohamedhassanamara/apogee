import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/time/day.dart';

class MeTab extends ConsumerWidget {
  const MeTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sleep = ref.watch(sleepStatsProvider).value;
    Widget row(IconData i, String t, String path, [String? d]) =>
        ListRow(icon: i, title: t, detail: d, chevron: true, onTap: () => context.push(path));
    return AppPage(
      back: false,
      title: tr('Me'),
      children: [
        SectionHeader(tr('Life'), top: 0),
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
            row(LucideIcons.smartphone, tr('Screen time'), '/screentime', tr('Budgets, blocks and time won back')),
            row(LucideIcons.briefcase, tr('Work'), '/work', tr('Sessions, hours and shutdown')),
          ],
        ),
        SectionHeader(tr('App')),
        RowGroup(
          children: [
            row(LucideIcons.bell, tr('Reminders'), '/notifications'),
            if (kDebugMode) row(LucideIcons.wrench, 'Developer', '/dev'),
          ],
        ),
      ],
    );
  }
}
