import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/format.dart';
import '../../app/mission_service.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../server/mission_server.dart' show MissionStatus;
import '../../domain/content/tools.dart';

/// Everything that is not needed every day: tools, learning, the laptop and settings.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), m = ref.watch(missionProvider), on = m.status == MissionStatus.on;
    final active = tools.where((t) => s.tool(t.key)).toList();
    Widget row(IconData i, String t, String path, [String? d]) =>
        ListRow(icon: i, title: t, detail: d, chevron: true, onTap: () => context.push(path));
    return AppPage(
      title: tr('Profile'),
      bottomPadding: Space.xxxl,
      children: [
        RowGroup(
          children: [
            row(LucideIcons.compass, tr('Your plan'), '/my-plan', tr('What you want, and how you get there')),
            row(LucideIcons.lightbulb, tr('How Apogee works'), '/how', tr('Capture, Choose, Do, Close')),
            row(LucideIcons.graduationCap, tr('Learn'), '/learn', tr('Short practices for every part')),
          ],
        ),
        SectionHeader(tr('Tools')),
        Anchor(
          'profile.tools',
          child: RowGroup(
            children: [
              for (final t in active)
                ListRow(icon: lineIcon(t.icon), title: trMsg(t.title), chevron: true, onTap: () => context.push(t.path)),
              row(
                LucideIcons.blocks,
                active.isEmpty ? tr('Add a tool') : tr('Add or change tools'),
                '/tools',
                active.isEmpty ? tr('Habits, sleep, social media limits and more') : null,
              ),
            ],
          ),
        ),
        SectionHeader(tr('Laptop')),
        Anchor(
          'profile.laptop',
          child: RowGroup(
            children: [
              row(
                LucideIcons.laptop,
                tr('Use Apogee on your laptop'),
                '/mission',
                on
                    ? tr('Mission Control is on: {url}', {'url': m.url ?? tr('No network')})
                    : tr('Mission Control, in any browser on your Wi-Fi'),
              ),
            ],
          ),
        ),
        SectionHeader(tr('App')),
        RowGroup(
          children: [
            row(LucideIcons.settings, tr('Settings'), '/settings'),
            row(LucideIcons.bell, tr('Reminders'), '/notifications'),
            row(LucideIcons.shieldCheck, tr('Your data'), '/data', tr('Backup, export, archive, delete')),
            if (kDebugMode) row(LucideIcons.wrench, 'Developer', '/dev'),
          ],
        ),
      ],
    );
  }
}
