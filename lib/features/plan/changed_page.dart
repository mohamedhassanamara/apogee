import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/tools.dart';

/// Shown once to people who knew the app before.
class ChangedPage extends ConsumerWidget {
  const ChangedPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), mine = tools.where((t) => s.tool(t.key)).map((t) => trMsg(t.title)).toList();
    Future<void> close() async {
      final router = GoRouter.of(context);
      await ref.set('whatChanged', false);
      router.canPop() ? router.pop() : router.go('/today');
    }

    Widget line(IconData i, String title, String text) => Padding(
      padding: const EdgeInsets.only(bottom: Space.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(i, size: 24, color: context.c.primaryText),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.t.section),
                Text(text, style: context.t.secondary),
              ],
            ),
          ),
        ],
      ),
    );
    return AppPage(
      title: tr('Apogee is simpler now'),
      subtitle: tr('Nothing you entered was lost. Some things have a new place.'),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(tr('Show me Today'), expand: true, onTap: close),
          if (mine.isNotEmpty) ...[
            const SizedBox(height: Space.sm),
            AppButton(
              tr('Open my tools'),
              kind: ButtonKind.ghost,
              expand: true,
              onTap: () async {
                final router = GoRouter.of(context);
                await close();
                await router.push<void>('/tools');
              },
            ),
          ],
        ],
      ),
      children: [
        line(LucideIcons.sunMedium, tr('Today shows one thing'), tr('What to do now, with one Start button. The timer opens by itself.')),
        line(
          LucideIcons.blocks,
          mine.isEmpty ? tr('Extras are now Tools') : tr('Your tools are still on'),
          mine.isEmpty
              ? tr('Habits, sleep, reading and others wait under your profile.')
              : tr('{list}: open them with the round button at the top right.', {'list': mine.join(', ')}),
        ),
        line(LucideIcons.chartNoAxesColumnIncreasing, tr('Progress has the rest'), tr('Your streak, your station and the Weekly Reset.')),
        line(LucideIcons.flame, tr('Same streak, same XP'), tr('Coins now arrive when you complete a day or reach a level.')),
      ],
    );
  }
}
