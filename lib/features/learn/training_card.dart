import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/tutorial.dart';
import '../../domain/content/tutorials.gen.dart';
import 'offer.dart';

/// The next practice, in the order of the list. It is the one offer of its day, and it never comes back after "Not now".
final nextPracticeProvider = Provider<Tutorial?>((ref) {
  final s = ref.watch(settingsProvider), known = {...s.strings('learned'), ...s.strings('offered')};
  if (!ref.watch(offersOnProvider) || ref.watch(practiceProvider) || s.text('tipDay') == ref.watch(todayProvider)) return null;
  return tutorials.where((t) => t.phone && !known.contains(t.id)).firstOrNull;
});

/// Explains one part of the station a day, by doing.
class TrainingCard extends ConsumerWidget {
  const TrainingCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(nextPracticeProvider), all = tutorials.where((t) => t.phone).toList();
    Future<void> seen() => ref.act('learn.offer', {'id': t!.id}, true);
    return Reveal(
      visible: t != null,
      child: t == null
          ? const SizedBox()
          : Padding(
              padding: const EdgeInsets.only(top: Space.md),
              child: AppCard(
                color: context.c.calmSoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Practice {a} of {b}', {'a': all.indexOf(t) + 1, 'b': all.length}),
                      style: context.t.caption.copyWith(color: context.c.calmText),
                    ),
                    const SizedBox(height: Space.xs),
                    Text(trMsg(t.title), style: context.t.section),
                    const SizedBox(height: Space.xs),
                    Text(trMsg(t.what), style: context.t.secondary),
                    const SizedBox(height: Space.md),
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.sm,
                      children: [
                        AppButton(
                          tr('Show me ({n} sec)', {'n': t.sec}),
                          kind: ButtonKind.calm,
                          compact: true,
                          onTap: () async {
                            final router = GoRouter.of(context);
                            await seen();
                            await router.push('/learn/${t.id}?go=1');
                          },
                        ),
                        AppButton(tr('Not now'), kind: ButtonKind.ghost, compact: true, onTap: seen),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
