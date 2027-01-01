import '../entities/entities.dart';
import '../msg.dart';

/// Every name of the game world. Rename the theme here, no logic depends on these words.
abstract final class World {
  static const station = Msg('Station'), altitude = Msg('Altitude'), currency = Msg('Coins'), companion = Msg('Juno');
  static const drift = Msg('The Drift'), backlog = Msg('The Backlog');
  static const ranks = [Msg('Cadet'), Msg('Pilot'), Msg('Navigator'), Msg('Engineer'), Msg('Commander'), Msg('Captain'), Msg('Admiral')];
  static const modules = <ModuleKey, Msg>{
    ModuleKey.sleepPod: Msg('Sleep Pod'),
    ModuleKey.gymBay: Msg('Gym Bay'),
    ModuleKey.library: Msg('Library'),
    ModuleKey.workDeck: Msg('Work Deck'),
    ModuleKey.focusDome: Msg('Focus Dome'),
    ModuleKey.commsTower: Msg('Comms Tower'),
    ModuleKey.greenhouse: Msg('Greenhouse'),
  };
  static const moduleHints = <ModuleKey, Msg>{
    ModuleKey.sleepPod: Msg('Grows with nights on plan'),
    ModuleKey.gymBay: Msg('Grows with workouts'),
    ModuleKey.library: Msg('Grows with reading time'),
    ModuleKey.workDeck: Msg('Grows with finished tasks and work sessions'),
    ModuleKey.focusDome: Msg('Grows with focus time'),
    ModuleKey.commsTower: Msg('Grows with days within your social budget'),
    ModuleKey.greenhouse: Msg('Grows with habits you keep'),
  };
}

class CatalogItem {
  const CatalogItem(this.key, this.kind, this.title, this.price);
  final String key;
  final ShopKind kind;
  final Msg title;

  /// 0 for what is earned and never sold.
  final int price;
}

const shopCatalog = <CatalogItem>[
  CatalogItem('theme.tide', ShopKind.theme, Msg('Tide'), 180),
  CatalogItem('theme.moss', ShopKind.theme, Msg('Moss'), 180),
  CatalogItem('theme.sunrise', ShopKind.theme, Msg('Sunrise'), 260),
  CatalogItem('theme.saffron', ShopKind.theme, Msg('Saffron'), 260),
  CatalogItem('decor.flag', ShopKind.decoration, Msg('Signal flag'), 60),
  CatalogItem('decor.lamp', ShopKind.decoration, Msg('Warm lamp'), 80),
  CatalogItem('decor.antenna', ShopKind.decoration, Msg('Copper antenna'), 110),
  CatalogItem('decor.garden', ShopKind.decoration, Msg('Window garden'), 140),
  CatalogItem('decor.telescope', ShopKind.decoration, Msg('Telescope'), 190),
  CatalogItem('decor.kite', ShopKind.decoration, Msg('Solar kite'), 240),
  CatalogItem('decor.beacon', ShopKind.decoration, Msg('Season beacon'), 0),
  CatalogItem('outfit.scarf', ShopKind.outfit, Msg('Red scarf'), 90),
  CatalogItem('outfit.cap', ShopKind.outfit, Msg('Captain cap'), 150),
  CatalogItem('outfit.headphones', ShopKind.outfit, Msg('Headphones'), 170),
  CatalogItem('outfit.flower', ShopKind.outfit, Msg('Flower'), 70),
  CatalogItem('sound.ocean', ShopKind.soundscape, Msg('Ocean'), 120),
  CatalogItem('sound.wind', ShopKind.soundscape, Msg('High wind'), 120),
  CatalogItem('sound.fire', ShopKind.soundscape, Msg('Fireplace'), 160),
  CatalogItem('boost.day', ShopKind.boost, Msg('Tailwind: 1.5× XP for one day'), 150),
];
