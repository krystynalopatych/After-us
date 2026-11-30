import 'package:domain/inventory/model/water_bottle.dart';
import 'package:domain/inventory/model/water_kind.dart';
import 'package:domain/material/model/game_material.dart';
import 'package:domain/pollution/model/pollution_zone.dart';

enum InventoryItem {
  cattailRoot(
    hunger: 10,
    zone: .water,
  ),
  cattailRootCooked(
    hunger: 20,
    zone: .water,
  ),
  algae(
    hunger: 4,
    zone: .water,
  ),
  algaeSoaked(
    hunger: 10,
    zone: .water,
  ),
  berries(
    hunger: 10,
    thirst: 3,
    zone: .soil,
  ),
  mushrooms(
    hunger: 6,
    health: -10,
    zone: .soil,
  ),
  mushroomsCooked(
    hunger: 15,
    zone: .soil,
  ),
  potato(
    hunger: 12,
    zone: .soil,
  ),
  potatoBoiled(
    hunger: 20,
    zone: .soil,
  ),
  cleanWater(
    thirst: 35,
    water: .boiled,
  ),
  sodisLakeWater(
    thirst: 20,
    health: -15,
    zone: .water,
    water: .lake,
    bottle: .sodis,
  ),
  bottleLakeWater(
    thirst: 20,
    health: -15,
    zone: .water,
    water: .lake,
    bottle: .plastic,
  ),
  sodisStrainedWater(
    thirst: 25,
    health: -5,
    zone: .water,
    water: .strained,
    bottle: .sodis,
  ),
  bottleStrainedWater(
    thirst: 25,
    health: -5,
    zone: .water,
    water: .strained,
    bottle: .plastic,
  ),
  sodisFilteredWater(
    thirst: 35,
    water: .filtered,
    bottle: .sodis,
  ),
  bottleFilteredWater(
    thirst: 35,
    water: .filtered,
    bottle: .plastic,
  ),
  sodisCleanWater(
    thirst: 30,
    water: .disinfected,
    bottle: .sodis,
  ),
  sodisBottle,
  prefilter,
  cookingPot,
  rocketStove,
  waterFilter,
  cloggedWaterFilter,
  clayFridge,
  gardenBed,
  greenhouse,
  wetCardboard,
  electronics(
    airPoints: 5,
    pollutesWater: true,
    pollutesSoil: true,
  ),
  lye,
  soap,
  ecoBrick,
  myceliumBlock,
  moserLamp;

  final double hunger;
  final double thirst;
  final double health;
  final PollutionZone? zone;
  final WaterKind? water;
  final WaterBottle? bottle;
  final int airPoints;
  final bool pollutesWater;
  final bool pollutesSoil;

  const InventoryItem({
    this.hunger = 0,
    this.thirst = 0,
    this.health = 0,
    this.zone,
    this.water,
    this.bottle,
    this.airPoints = 0,
    this.pollutesWater = false,
    this.pollutesSoil = false,
  });

  bool get isConsumable => hunger > 0 || thirst > 0;

  bool get isDrink => thirst > hunger;

  bool get isPerishable => hunger > 0 && !isDrink;

  InventoryItem? get emptyBottle => switch (bottle) {
    .sodis => sodisBottle,
    .plastic || null => null,
  };

  GameMaterial? get container => switch (bottle) {
    .plastic => GameMaterial.plastic,
    .sodis || null => null,
  };

  static InventoryItem filledWith(
    WaterKind water,
    WaterBottle bottle,
  ) => values.firstWhere((item) => item.water == water && item.bottle == bottle);
}
