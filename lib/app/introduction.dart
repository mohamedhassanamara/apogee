import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/ui.dart';
import '../domain/content/introduction.dart';
import '../domain/entities/entities.dart';
import '../domain/time/day.dart';
import 'actions.dart';
import 'providers.dart';

final dayNumberProvider = Provider<int>((ref) {
  final today = ref.watch(todayProvider);
  return Day.diff(ref.watch(settingsProvider).text('firstDay') ?? today, today) + 1;
});

/// Keys of the parts that have arrived.
final openPartsProvider = Provider<Set<String>>((ref) {
  final s = ref.watch(settingsProvider), n = ref.watch(dayNumberProvider);
  return {
    for (final i in introductions)
      if (i.open(dayNumber: n, everything: s.flag('showEverything'), chosen: (s['intents']! as List).cast())) i.key,
  };
});

/// The one introduction to show on Today, the oldest first.
final introductionProvider = Provider<Introduction?>((ref) {
  final s = ref.watch(settingsProvider), n = ref.watch(dayNumberProvider), seen = s['introSeen']! as List;
  // Who wants everything at once has seen the list. The laptop tour is offered once to everybody.
  return introductions.where((i) => n >= i.day && !seen.contains(i.key) && (i.key == 'mission' || !s.flag('showEverything'))).firstOrNull;
});

class IntroductionCard extends ConsumerWidget {
  const IntroductionCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final i = ref.watch(introductionProvider);
    Future<void> seen() async {
      final old = (ref.read(settingsProvider)['introSeen']! as List).cast<String>();
      await ref.set('introSeen', {...old, i!.key}.toList());
    }

    return Reveal(
      visible: i != null,
      child: i == null
          ? const SizedBox()
          : Padding(
              padding: const EdgeInsets.only(top: Space.md),
              child: AppCard(
                color: context.c.calmSoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('New for you'), style: context.t.caption.copyWith(color: context.c.calmText)),
                    const SizedBox(height: Space.xs),
                    Text(trMsg(i.title), style: context.t.section),
                    const SizedBox(height: Space.xs),
                    Text(trMsg(i.body), style: context.t.secondary),
                    const SizedBox(height: Space.md),
                    Wrap(
                      spacing: Space.sm,
                      children: [
                        AppButton(
                          trMsg(i.action),
                          kind: ButtonKind.calm,
                          compact: true,
                          onTap: () {
                            unawaited(context.push(i.path));
                            unawaited(seen());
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
