import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/entities/entities.dart';
import '../../platform/device.dart';

/// Free sounds first, then the ones from the shop.
const soundscapes = <(String, String, IconData, String?)>[
  ('none', 'Silence', LucideIcons.volumeOff, null),
  ('rain', 'Rain', LucideIcons.cloudRain, null),
  ('brown', 'Brown noise', LucideIcons.audioLines, null),
  ('engine', 'Engine hum', LucideIcons.rocket, null),
  ('ocean', 'Ocean', LucideIcons.waves, 'sound.ocean'),
  ('wind', 'High wind', LucideIcons.wind, 'sound.wind'),
  ('fire', 'Fireplace', LucideIcons.flame, 'sound.fire'),
];
String soundscapeName(String key) => switch (key) {
  'rain' => tr('Rain'),
  'brown' => tr('Brown noise'),
  'engine' => tr('Engine hum'),
  'ocean' => tr('Ocean'),
  'wind' => tr('High wind'),
  'fire' => tr('Fireplace'),
  _ => tr('Silence'),
};

final ownedProvider = FutureProvider((ref) async => {for (final i in await ref.listOf<ShopItem>('shopItem', where: 'owned = 1')) i.key: i});

Future<void> startChosenSoundscape(WidgetRef ref) async {
  final s = ref.read(settingsProvider);
  if (s.text('soundscape') != 'none') await Device.soundscape(s.text('soundscape'), volume: (s['soundscapeVolume']! as num).toDouble());
}

Future<void> stopSoundscape() => Device.soundscape(null);

class SoundscapeRow extends ConsumerWidget {
  const SoundscapeRow({super.key, this.live = false});
  final bool live;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider), current = s.text('soundscape')!;
    return ListRow(
      icon: soundscapes.firstWhere((x) => x.$1 == current, orElse: () => soundscapes.first).$3,
      title: soundscapeName(current),
      detail: tr('Background sound'),
      chevron: true,
      onTap: () => showAppSheet<void>(
        context,
        title: tr('Background sound'),
        builder: (_) => _Sheet(live: live),
      ),
    );
  }
}

class _Sheet extends ConsumerStatefulWidget {
  const _Sheet({required this.live});
  final bool live;
  @override
  ConsumerState<_Sheet> createState() => _SheetState();
}

class _SheetState extends ConsumerState<_Sheet> {
  double? dragging;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider), current = s.text('soundscape')!, volume = (s['soundscapeVolume']! as num).toDouble();
    final owned = ref.watch(ownedProvider).value ?? const {};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RowGroup(
          children: [
            for (final (key, _, icon, item) in soundscapes)
              if (item == null || owned.containsKey(item))
                ListRow(
                  icon: icon,
                  title: soundscapeName(key),
                  trailing: key == current ? Icon(LucideIcons.check, color: context.c.primaryText) : null,
                  onTap: () async {
                    Feedbacks.select();
                    await ref.set('soundscape', key);
                    // A short preview even before the session starts.
                    await Device.soundscape(key == 'none' ? null : key, volume: volume);
                  },
                ),
          ],
        ),
        const SizedBox(height: Space.md),
        Row(
          children: [
            Icon(LucideIcons.volume1, color: context.c.textMuted),
            Expanded(
              child: Slider(
                value: dragging ?? volume,
                label: tr('Volume'),
                onChanged: (v) {
                  setState(() => dragging = v);
                  Device.soundscape(current == 'none' ? null : current, volume: v);
                },
                onChangeEnd: (v) => ref.set('soundscapeVolume', v),
              ),
            ),
          ],
        ),
        AppButton(
          tr('Done'),
          onTap: () {
            if (!widget.live) stopSoundscape();
            Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
