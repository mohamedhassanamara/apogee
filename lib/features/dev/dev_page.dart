import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../core/ui.dart';
import '../../data/dev/seeder.dart';
import 'gallery.dart';

/// Debug builds only. Never translated and never reachable in release.
class DevPage extends ConsumerWidget {
  const DevPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPage(
    title: 'Developer',
    children: [
      RowGroup(
        children: [
          ListRow(
            icon: LucideIcons.palette,
            title: 'Design gallery',
            chevron: true,
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DesignGallery())),
          ),
          ListRow(
            icon: LucideIcons.databaseZap,
            title: 'Fill with demo data',
            onTap: () async {
              await seedDemo(ref.app);
              toast('Demo data ready');
            },
          ),
          ListRow(
            icon: LucideIcons.layers,
            title: 'Demo data with 5,000 tasks',
            onTap: () async {
              await seedDemo(ref.app, extraTasks: 5000);
              toast('Demo data ready');
            },
          ),
        ],
      ),
    ],
  );
}
