import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/world.dart';
import '../../domain/game/economy.dart';

class StationTab extends ConsumerWidget {
  const StationTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stationProvider).value;
    if (s == null) return const Scaffold();
    return AppPage(
      back: false,
      title: trMsg(World.station),
      children: [
        for (final m in s.modules)
          ListRow(title: trMsg(World.modules[m.key]!), detail: tr('Level {n}', {'n': Economy.moduleLevel(m.points)})),
      ],
    );
  }
}
