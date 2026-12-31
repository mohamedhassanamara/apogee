import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/world.dart';
import '../../domain/entities/entities.dart';
import 'art.dart';
import 'art.gen.dart';
import 'station_scene.dart';
import 'station_page.dart';

/// Tap one module, then another: they change places. Decorations belong to the chosen module.
class ArrangePage extends ConsumerStatefulWidget {
  const ArrangePage({super.key});
  @override
  ConsumerState<ArrangePage> createState() => _ArrangePageState();
}

class _ArrangePageState extends ConsumerState<ArrangePage> {
  ModuleKey? picked;

  Future<void> save(List<StationModule> modules) => ref.act('station.arrange', {
    'modules': [
      for (final m in modules) {'key': m.key.name, 'slot': m.slot, 'decorations': m.decorations},
    ],
  }, true);

  Future<void> tap(ModuleKey k, List<StationModule> all) async {
    Feedbacks.select();
    if (picked == null || picked == k) return setState(() => picked = picked == k ? null : k);
    final a = all.firstWhere((m) => m.key == picked), b = all.firstWhere((m) => m.key == k);
    setState(() => picked = null);
    await save([for (final m in all) m.copyWith(slot: m == a ? b.slot : (m == b ? a.slot : m.slot))]);
  }

  Future<void> place(ShopItem d, StationModule on, List<StationModule> all) async {
    final there = d.equipped && on.decorations.contains(d.key);
    if (!there && on.decorations.length >= 3) return toastError(tr('Three decorations per module are enough.'));
    if (!d.equipped) await ref.act('shop.equip', {'id': d.id}, true);
    await save([
      for (final m in all) m.copyWith(decorations: [...m.decorations.where((x) => x != d.key), if (m.key == on.key && !there) d.key]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stationProvider).value;
    final decor = (ref.watch(shopProvider).value ?? const <ShopItem>[]).where((i) => i.kind == ShopKind.decoration && i.owned).toList();
    if (s == null) return const Scaffold();
    final on = s.modules.where((m) => m.key == picked).firstOrNull, c = context.c;
    return AppPage(
      title: tr('Arrange'),
      subtitle: on == null
          ? tr('Tap a module to move or decorate it.')
          : tr('Tap another module to swap it with {name}, or choose decorations below.', {'name': trMsg(World.modules[on.key]!)}),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Radii.lg),
          child: LayoutBuilder(
            builder: (context, b) {
              final k = b.maxWidth / StationScene.box.width;
              return Stack(
                children: [
                  StationScene(
                    modules: sceneOf(s, decorInUse(decor)),
                    altitude: s.altitude,
                    decorations: decorInUse(decor),
                    semantic: (m) => m.key == picked
                        ? tr('{name}, chosen', {'name': trMsg(World.modules[m.key]!)})
                        : tr('Choose {name}', {'name': trMsg(World.modules[m.key]!)}),
                    onModule: (m) => tap(m, s.modules),
                  ),
                  if (on != null)
                    AnimatedPositioned(
                      duration: Motion.of(context, Motion.standard),
                      curve: Motion.settleCurve,
                      left: sceneSlots[on.slot].$1 * k,
                      top: sceneSlots[on.slot].$2 * k,
                      width: 96 * k,
                      height: 84 * k,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Radii.md),
                            border: Border.all(color: c.primary, width: 3),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        SectionHeader(tr('Decorations')),
        if (decor.isEmpty)
          EmptyState(
            icon: LucideIcons.lampDesk,
            title: tr('No decorations yet'),
            body: tr('A lamp, a flag or a small garden make the station yours.'),
            action: tr('Open shop'),
            onAction: () => context.push('/shop'),
          )
        else
          RowGroup(
            children: [
              for (final d in decor)
                ListRow(
                  leading: Padding(
                    padding: const EdgeInsetsDirectional.only(end: Space.md),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(child: Art(decorArt[d.key.split('.').last]!, size: 40, box: const Size(40, 42))),
                    ),
                  ),
                  title: tr(d.title),
                  detail: switch (s.modules.where((m) => d.equipped && m.decorations.contains(d.key)).firstOrNull) {
                    final m? => tr('On {name}', {'name': trMsg(World.modules[m.key]!)}),
                    _ => d.equipped ? tr('On the main hull') : tr('Put away'),
                  },
                  trailing: on == null
                      ? AppSwitch(
                          value: d.equipped,
                          label: tr(d.title),
                          onChanged: (v) => ref.act('shop.equip', {'id': d.id, 'on': v}, true),
                        )
                      : AppButton(
                          d.equipped && on.decorations.contains(d.key) ? tr('Take off') : tr('Put here'),
                          compact: true,
                          kind: ButtonKind.tonal,
                          onTap: () => place(d, on, s.modules),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}
