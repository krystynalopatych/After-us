import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/material/model/game_material.dart';

enum PickupKind {
  plastic(
    material: .plastic,
    hint: 'A clear bottle... If I fill it with water and leave it in the sun, maybe the sun will kill the germs?',
  ),
  cloth(
    material: .cloth,
    hint: 'If I fold this cloth a few times, I can strain the water before the sun does the rest.',
  ),
  sand(
    material: .sand,
    hint: 'Clean sand... Water comes out clearer when it slowly runs through sand.',
  ),
  wood(
    material: .wood,
    hint: 'Dry branches. Boiling water on a fire is the surest way to make it safe... and charcoal could clean it too.',
  ),
  metal(
    material: .metal,
    hint: 'Scrap metal. Good enough for a cooking pot... With a bit more I could build a stove that eats less wood.',
  ),
  organics(
    material: .organics,
    hint: "Food scraps. If I bury them, they'll turn into compost for the soil.",
  ),
  cattail(
    item: .cattailRoot,
    hint: "Cattail root. Raw it's tough, but cooked it should be filling.",
  ),
  algae(
    item: .algae,
    hint: 'Algae... Edible, but salty and hard. Maybe soaking them in clean water would help.',
  ),
  berryBush(
    item: .berries,
    hint: "Berries! Food and a little water. But I shouldn't eat only these all day.",
  ),
  clay(
    material: .clay,
    hint: "Clay on the shore... If I shape it and fire it on the campfire, I'll have real pots.",
  ),
  cardboard(
    material: .cardboard,
    hint: 'Cardboard. Soaked in water, it could become a soft bed for mushrooms.',
  ),
  seeds(
    material: .seeds,
    hint: "Seeds! I shouldn't eat them... Planted in good soil, they'll feed me for days.",
  ),
  mushroomStump(
    item: .mushrooms,
    hint: "Mushrooms on a stump. Raw they'll make me sick... better boil them, or save one to grow more.",
  ),
  oil(
    material: .oil,
    hint: 'Old engine oil... It would burn, but the smoke would be awful. Mixed with lye, it could become soap.',
  ),
  chlorine(
    material: .chlorine,
    hint: 'Chlorine. A few drops keep water clean for a long time... It could make a lamp that never runs out.',
  ),
  electronics(
    item: .electronics,
    hint: "Old wires and boards. They take up space... and there's poison inside if I break them open.",
  );

  final GameMaterial? material;
  final InventoryItem? item;
  final String hint;

  const PickupKind({
    this.material,
    this.item,
    required this.hint,
  });

  String get trashName => material?.name ?? item?.name ?? name;

  int get airPoints => material?.airPoints ?? item?.airPoints ?? 0;

  bool get pollutesWater => material?.pollutesWater ?? item?.pollutesWater ?? false;

  bool get pollutesSoil => material?.pollutesSoil ?? item?.pollutesSoil ?? false;

  bool get isLiquid => material?.isLiquid ?? false;

  bool get isTrash => material != null || item == .electronics;
}
