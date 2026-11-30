import 'package:domain/compost/model/compost_pit.dart';
import 'package:domain/construction/model/construction.dart';
import 'package:domain/day/model/game_day.dart';
import 'package:domain/fridge/model/fridge.dart';
import 'package:domain/garden/model/garden_bed.dart';
import 'package:domain/goal/model/counted_goal.dart';
import 'package:domain/inventory/model/inventory_stack.dart';
import 'package:domain/location/model/game_location.dart';
import 'package:domain/material/model/material_stock.dart';
import 'package:domain/mushroom/model/mushroom_farm.dart';
import 'package:domain/mycelium/model/mycelium_patch.dart';
import 'package:domain/pickup/model/pickup.dart';
import 'package:domain/player/model/meals_eaten.dart';
import 'package:domain/player/model/player_stats.dart';
import 'package:domain/pollution/model/pollution.dart';
import 'package:domain/progress/model/game_level.dart';
import 'package:domain/shelter/model/shelter.dart';
import 'package:domain/station/model/campfire_uses.dart';
import 'package:domain/station/model/station.dart';
import 'package:domain/sun_spot/model/sun_bottle.dart';
import 'package:equatable/equatable.dart';

final class GameSave extends Equatable {
  final GameLevel level;
  final GameLocation location;
  final DateTime savedAt;
  final GameDay day;
  final PlayerStats stats;
  final List<MaterialStock> materials;
  final List<InventoryStack> inventory;
  final List<Pickup> pickups;
  final Pollution pollution;
  final Set<Construction> constructions;
  final Set<Station> stations;
  final SunBottle? sunBottle;
  final CampfireUses campfireUses;
  final CompostPit compostPit;
  final MealsEaten meals;
  final Fridge fridge;
  final GardenBed gardenBed;
  final MushroomFarm mushroomFarm;
  final MyceliumPatch myceliumPatch;
  final List<Shelter> shelters;
  final Map<CountedGoal, int> goalCounts;
  final int filterBottles;

  const GameSave({
    required this.level,
    required this.location,
    required this.savedAt,
    required this.day,
    required this.stats,
    required this.materials,
    required this.inventory,
    required this.pickups,
    required this.pollution,
    required this.constructions,
    required this.stations,
    this.sunBottle,
    this.campfireUses = const .none(),
    this.compostPit = const .empty(),
    this.meals = const .none(),
    this.fridge = const .empty(),
    this.gardenBed = const .none(),
    this.mushroomFarm = const .none(),
    this.myceliumPatch = const .empty(),
    this.shelters = const [Shelter.empty(), Shelter.empty()],
    this.goalCounts = const {},
    this.filterBottles = 0,
  });

  GameSave copyWith({
    GameLevel? level,
    GameLocation? location,
    DateTime? savedAt,
    GameDay? day,
    PlayerStats? stats,
    List<MaterialStock>? materials,
    List<InventoryStack>? inventory,
    List<Pickup>? pickups,
    Pollution? pollution,
    Set<Construction>? constructions,
    Set<Station>? stations,
    SunBottle? Function()? sunBottle,
    CampfireUses? campfireUses,
    CompostPit? compostPit,
    MealsEaten? meals,
    Fridge? fridge,
    GardenBed? gardenBed,
    MushroomFarm? mushroomFarm,
    MyceliumPatch? myceliumPatch,
    List<Shelter>? shelters,
    Map<CountedGoal, int>? goalCounts,
    int? filterBottles,
  }) => GameSave(
    level: level ?? this.level,
    location: location ?? this.location,
    savedAt: savedAt ?? this.savedAt,
    day: day ?? this.day,
    stats: stats ?? this.stats,
    materials: materials ?? this.materials,
    inventory: inventory ?? this.inventory,
    pickups: pickups ?? this.pickups,
    pollution: pollution ?? this.pollution,
    constructions: constructions ?? this.constructions,
    stations: stations ?? this.stations,
    sunBottle: sunBottle != null ? sunBottle() : this.sunBottle,
    campfireUses: campfireUses ?? this.campfireUses,
    compostPit: compostPit ?? this.compostPit,
    meals: meals ?? this.meals,
    fridge: fridge ?? this.fridge,
    gardenBed: gardenBed ?? this.gardenBed,
    mushroomFarm: mushroomFarm ?? this.mushroomFarm,
    myceliumPatch: myceliumPatch ?? this.myceliumPatch,
    shelters: shelters ?? this.shelters,
    goalCounts: goalCounts ?? this.goalCounts,
    filterBottles: filterBottles ?? this.filterBottles,
  );

  @override
  List<Object?> get props => [
    level,
    location,
    savedAt,
    day,
    stats,
    materials,
    inventory,
    pickups,
    pollution,
    constructions,
    stations,
    sunBottle,
    campfireUses,
    compostPit,
    meals,
    fridge,
    gardenBed,
    mushroomFarm,
    myceliumPatch,
    shelters,
    goalCounts,
    filterBottles,
  ];
}
