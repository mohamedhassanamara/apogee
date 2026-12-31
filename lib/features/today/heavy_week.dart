import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';

/// Seven mornings in a row with low energy. Said once, then never again.
final heavyWeekProvider = FutureProvider<bool>((ref) async {
  if (ref.watch(settingsProvider).text('lowEnergyHintShown') != null) return false;
  final today = ref.watch(todayProvider);
  final l = await ref.listOf<CheckIn>(
    'checkIn',
    where: "kind = 'morning' AND energy IS NOT NULL AND logical_day >= ?",
    args: [Day.add(today, -7)],
  );
  final low = {
    for (final c in l)
      if (c.energy! <= 2) c.logicalDay,
  };
  // The streak may end yesterday, before today's check-in.
  return [0, -1].any((end) => List.generate(7, (i) => Day.add(today, end - i)).every(low.contains));
});

class HeavyWeekCard extends ConsumerWidget {
  const HeavyWeekCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(heavyWeekProvider).value ?? false;
    void close() => ref.set('lowEnergyHintShown', ref.read(todayProvider));
    return Reveal(
      visible: show,
      child: Padding(
        padding: const EdgeInsets.only(top: Space.md),
        child: AppCard(
          color: context.c.calmSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('A lighter week is a good plan'), style: context.t.section),
              const SizedBox(height: Space.xs),
              Text(
                tr(
                  'Your energy has been low for seven mornings in a row. Keep only what matters, and let the rest wait. It can also help to talk to someone you trust.',
                ),
                style: context.t.secondary,
              ),
              const SizedBox(height: Space.md),
              Wrap(
                spacing: Space.sm,
                children: [
                  AppButton(
                    tr('Make today lighter'),
                    kind: ButtonKind.calm,
                    compact: true,
                    onTap: () {
                      close();
                      ref.act('day.lowPower', {'on': true});
                    },
                  ),
                  AppButton(tr('Close'), kind: ButtonKind.ghost, compact: true, onTap: close),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
