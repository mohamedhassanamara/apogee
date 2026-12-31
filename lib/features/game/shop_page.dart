import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/actions.dart';
import '../../app/providers.dart';
import '../../core/ui.dart';
import '../../domain/content/juno.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time/day.dart';
import '../session/soundscape.dart' show soundscapes;
import 'art.dart';
import 'art.gen.dart';
import 'juno.dart';
import 'station_page.dart';

class ShopPage extends ConsumerWidget {
  const ShopPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(shopProvider).value ?? const <ShopItem>[], coins = ref.watch(stationProvider).value?.coins ?? 0;
    List<ShopItem> of(ShopKind k) => items.where((i) => i.kind == k).toList();
    final rewards = of(ShopKind.reward);
    return AppPage(
      title: tr('Shop'),
      subtitle: tr('Coins arrive when you complete a day or reach a level. Nothing here costs money.'),
      actions: [CoinChip(coins)],
      children: [
        SectionHeader(tr('Your own rewards'), top: 0, action: rewards.isEmpty ? null : tr('Add'), onAction: () => _edit(context, null)),
        if (rewards.isEmpty)
          EmptyState(
            icon: LucideIcons.gift,
            title: tr('Save up for something real'),
            body: tr('A cinema night for 400 coins, a long bath for 80. You decide what it is and what it costs.'),
            action: tr('Add a reward'),
            onAction: () => _edit(context, null),
          )
        else
          RowGroup(
            children: [
              for (final i in rewards)
                ListRow(
                  icon: LucideIcons.gift,
                  title: i.title,
                  detail: i.timesBought == 0 ? null : tr('Enjoyed {n, plural, one{once} other{# times}}', {'n': i.timesBought}),
                  trailing: Price(i.price, enough: coins >= i.price),
                  onTap: () => _sheet(context, i),
                  onLongPress: () => _edit(context, i),
                ),
            ],
          ),
        for (final (kind, title) in [
          (ShopKind.outfit, tr('For Juno')),
          (ShopKind.decoration, tr('For the station')),
          (ShopKind.theme, tr('Colours')),
          (ShopKind.soundscape, tr('Session sounds')),
          (ShopKind.boost, tr('Boost')),
        ]) ...[
          SectionHeader(title),
          _Grid([for (final i in of(kind)) _Tile(i, coins, () => _sheet(context, i))]),
        ],
      ],
    );
  }

  void _sheet(BuildContext context, ShopItem i) => showAppSheet<void>(context, title: tr(i.title), builder: (_) => _ItemSheet(i.id));

  static void _edit(BuildContext context, ShopItem? i) =>
      showAppSheet<void>(context, title: i == null ? tr('New reward') : tr('Edit reward'), builder: (_) => _RewardForm(i));
}

/// Two columns that grow with the text.
class _Grid extends StatelessWidget {
  const _Grid(this.tiles);
  final List<Widget> tiles;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < tiles.length; i += 2)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : Space.md),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[i]),
                const SizedBox(width: Space.md),
                Expanded(child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox()),
              ],
            ),
          ),
        ),
    ],
  );
}

class Price extends StatelessWidget {
  const Price(this.price, {super.key, this.enough = true});
  final int price;
  final bool enough;
  @override
  Widget build(BuildContext context) {
    final color = enough ? context.c.text : context.c.textFaint;
    return Semantics(
      label: tr('{n, plural, one{# coin} other{# coins}}', {'n': price}),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.circleDollarSign, size: 16, color: enough ? context.c.warningText : color),
          const SizedBox(width: 5),
          Text('$price', style: context.t.label.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.i, {this.size = 84});
  final ShopItem i;
  final double size;
  @override
  Widget build(BuildContext context) {
    final c = context.c, name = i.key.split('.').last;
    Widget round(IconData icon, Color color, Color bg) => Container(
      width: size * 0.8,
      height: size * 0.8,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, color: color, size: size * 0.36),
    );
    return SizedBox(
      height: size * 1.22,
      child: Center(
        child: switch (i.kind) {
          ShopKind.outfit => JunoFigure(JunoMood.happy, size: size, outfit: name),
          ShopKind.decoration => Art(decorArt[name]!, size: size * 0.86, box: const Size(40, 42), live: true),
          ShopKind.theme => _Swatch(AccentTheme.byKey(name), size * 0.84),
          ShopKind.soundscape => round(soundscapes.firstWhere((s) => s.$4 == i.key).$3, c.calmText, c.calmSoft),
          ShopKind.boost => round(LucideIcons.wind, c.primaryText, c.primarySoft),
          ShopKind.reward => round(LucideIcons.gift, c.primaryText, c.primarySoft),
        },
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.a, this.size);
  final AccentTheme a;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.16),
    decoration: BoxDecoration(color: context.c.surfaceSunken, borderRadius: BorderRadius.circular(Radii.md)),
    child: Column(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            decoration: BoxDecoration(color: a.primary, borderRadius: BorderRadius.circular(Radii.pill)),
            alignment: Alignment.center,
            child: Icon(LucideIcons.play, size: size * 0.22, color: a.on),
          ),
        ),
        SizedBox(height: size * 0.09),
        Expanded(
          flex: 2,
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: a.primary, borderRadius: BorderRadius.circular(Radii.pill)),
                  child: const SizedBox.expand(),
                ),
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(color: context.c.line, borderRadius: BorderRadius.circular(Radii.pill)),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile(this.i, this.coins, this.onTap);
  final ShopItem i;
  final int coins;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(Space.md),
      borderColor: i.equipped ? c.primary : null,
      child: Column(
        children: [
          _Preview(i),
          const SizedBox(height: Space.sm),
          Text(tr(i.title), style: context.t.label, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          if (!i.owned || i.kind == ShopKind.boost)
            Price(i.price, enough: coins >= i.price)
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (i.equipped)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 4),
                    child: Icon(LucideIcons.check, size: 15, color: c.primaryText),
                  ),
                Text(i.equipped ? tr('In use') : tr('Yours'), style: context.t.caption.copyWith(color: i.equipped ? c.primaryText : null)),
              ],
            ),
        ],
      ),
    );
  }
}

class _ItemSheet extends ConsumerWidget {
  const _ItemSheet(this.id);
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final i = ref.watch(shopProvider).value?.where((x) => x.id == id).firstOrNull, coins = ref.watch(stationProvider).value?.coins ?? 0;
    if (i == null) return const SizedBox();
    final today = ref.watch(todayProvider);
    final again = i.kind == ShopKind.reward || i.kind == ShopKind.boost;
    final waiting = i.kind == ShopKind.boost && i.lastBoughtDay != null && Day.weekStart(i.lastBoughtDay!) == Day.weekStart(today);
    final buyable = (again || !i.owned) && !waiting;
    final missing = i.price - coins;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: _Preview(i, size: 140)),
        const SizedBox(height: Space.md),
        Text(
          switch (i.kind) {
            ShopKind.reward => tr('Your own treat. Buying it means: go and enjoy it.'),
            ShopKind.outfit => tr('Juno wears it everywhere, also on the laptop.'),
            ShopKind.decoration => tr('Appears on your station. You can place it under Arrange the station.'),
            ShopKind.theme => tr('Changes the main colour of the whole app.'),
            ShopKind.soundscape => tr('A new sound for your sessions. Choose it under More while a session runs.'),
            ShopKind.boost => tr('Everything you do today brings half as much XP on top. Once a week.'),
          },
          style: context.t.secondary,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Space.lg),
        if (waiting)
          Notice(
            i.lastBoughtDay == today ? tr('Active today.') : tr('Used this week. The next one is ready on Monday.'),
            icon: LucideIcons.wind,
          )
        else if (buyable) ...[
          if (missing > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: Column(
                children: [
                  ProgressLine(value: coins / i.price, color: context.c.warning, label: tr('Saved so far')),
                  const SizedBox(height: Space.sm),
                  Text(tr('{n, plural, one{# more coin} other{# more coins}} to go', {'n': missing}), style: context.t.secondary),
                ],
              ),
            ),
          AppButton(
            tr('Buy for {n} coins', {'n': i.price}),
            expand: true,
            onTap: missing > 0
                ? null
                : () async {
                    if (await ref.act('shop.buy', {'id': i.id}) == null) return;
                    Feedbacks.play(Sfx.coin);
                    // Wear it or put it up right away, that is why it was bought.
                    if (const {ShopKind.theme, ShopKind.outfit, ShopKind.decoration}.contains(i.kind)) {
                      await ref.act('shop.equip', {'id': i.id}, true);
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
          ),
        ] else if (i.kind != ShopKind.soundscape)
          AppButton(
            i.equipped ? tr('Put away') : tr('Use it'),
            kind: i.equipped ? ButtonKind.tonal : ButtonKind.primary,
            expand: true,
            onTap: () => ref.act('shop.equip', {'id': i.id, 'on': !i.equipped}, true),
          )
        else
          Notice(tr('Yours. Choose it under More while a session runs.'), icon: LucideIcons.check),
        if (i.custom) ...[
          const SizedBox(height: Space.sm),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  tr('Edit'),
                  kind: ButtonKind.ghost,
                  onTap: () {
                    final nav = Navigator.of(context), root = nav.context;
                    nav.pop();
                    ShopPage._edit(root, i);
                  },
                ),
              ),
              Expanded(
                child: AppButton(
                  tr('Remove'),
                  kind: ButtonKind.ghost,
                  onTap: () async {
                    final nav = Navigator.of(context);
                    if (await ref.act('reward.delete', {'id': i.id}) != null) nav.pop();
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _RewardForm extends ConsumerStatefulWidget {
  const _RewardForm(this.item);
  final ShopItem? item;
  @override
  ConsumerState<_RewardForm> createState() => _RewardFormState();
}

class _RewardFormState extends ConsumerState<_RewardForm> {
  late final title = TextEditingController(text: widget.item?.title);
  late num price = widget.item?.price ?? 200;
  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final nav = Navigator.of(context);
    if (await ref.act('reward.save', {'id': ?widget.item?.id, 'title': title.text.trim(), 'price': price}) != null) nav.pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppField(
        controller: title,
        label: tr('Reward'),
        hint: tr('Cinema night'),
        autofocus: widget.item == null,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: Space.lg),
      Text(tr('Price in coins'), style: context.t.secondary),
      const SizedBox(height: Space.xs),
      NumberStepper(value: price, min: 10, max: 5000, step: 10, label: tr('Price in coins'), onChanged: (v) => setState(() => price = v)),
      const SizedBox(height: Space.sm),
      Text(tr('A completed day brings 40 coins, a new level 60.'), style: context.t.secondary),
      const SizedBox(height: Space.lg),
      AppButton(tr('Save'), expand: true, onTap: title.text.trim().isEmpty ? null : save),
    ],
  );
}
