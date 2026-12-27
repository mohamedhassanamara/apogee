import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui.dart';

class MeTab extends ConsumerWidget {
  const MeTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPage(
    back: false,
    title: tr('Me'),
    children: [
      if (kDebugMode)
        RowGroup(
          children: [ListRow(icon: LucideIcons.wrench, title: 'Developer', chevron: true, onTap: () => context.push('/dev'))],
        ),
    ],
  );
}
