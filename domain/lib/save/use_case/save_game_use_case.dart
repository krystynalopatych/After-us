import 'package:domain/compost/repository/compost_repository.dart';
import 'package:domain/construction/repository/construction_repository.dart';
import 'package:domain/day/repository/day_repository.dart';
import 'package:domain/fridge/repository/fridge_repository.dart';
import 'package:domain/garden/repository/garden_bed_repository.dart';
import 'package:domain/goal/repository/goal_count_repository.dart';
import 'package:domain/inventory/repository/inventory_repository.dart';
import 'package:domain/location/repository/location_repository.dart';
import 'package:domain/material/repository/material_repository.dart';
import 'package:domain/mushroom/repository/mushroom_farm_repository.dart';
import 'package:domain/mycelium/repository/mycelium_repository.dart';
import 'package:domain/pickup/repository/pickup_repository.dart';
import 'package:domain/player/repository/meal_repository.dart';
import 'package:domain/player/repository/player_repository.dart';
import 'package:domain/pollution/repository/pollution_repository.dart';
import 'package:domain/progress/model/game_level.dart';
import 'package:domain/save/model/game_save.dart';
import 'package:domain/save/repository/save_repository.dart';
import 'package:domain/shelter/repository/shelter_repository.dart';
import 'package:domain/station/repository/campfire_repository.dart';
import 'package:domain/station/repository/station_repository.dart';
import 'package:domain/sun_spot/repository/sun_spot_repository.dart';
import 'package:domain/water_filter/repository/water_filter_repository.dart';

final class SaveGameUseCase {
  final CampfireRepository _campfireRepository;
  final CompostRepository _compostRepository;
  final ConstructionRepository _constructionRepository;
  final DayRepository _dayRepository;
  final FridgeRepository _fridgeRepository;
  final GardenBedRepository _gardenBedRepository;
  final GoalCountRepository _goalCountRepository;
  final InventoryRepository _inventoryRepository;
  final LocationRepository _locationRepository;
  final MaterialRepository _materialRepository;
  final MushroomFarmRepository _mushroomFarmRepository;
  final MyceliumRepository _myceliumRepository;
  final PickupRepository _pickupRepository;
  final MealRepository _mealRepository;
  final PlayerRepository _playerRepository;
  final PollutionRepository _pollutionRepository;
  final SaveRepository _saveRepository;
  final ShelterRepository _shelterRepository;
  final StationRepository _stationRepository;
  final SunSpotRepository _sunSpotRepository;
  final WaterFilterRepository _waterFilterRepository;

  const SaveGameUseCase({
    required this._campfireRepository,
    required this._compostRepository,
    required this._constructionRepository,
    required this._dayRepository,
    required this._fridgeRepository,
    required this._gardenBedRepository,
    required this._goalCountRepository,
    required this._inventoryRepository,
    required this._locationRepository,
    required this._materialRepository,
    required this._mushroomFarmRepository,
    required this._myceliumRepository,
    required this._pickupRepository,
    required this._mealRepository,
    required this._playerRepository,
    required this._pollutionRepository,
    required this._saveRepository,
    required this._shelterRepository,
    required this._stationRepository,
    required this._sunSpotRepository,
    required this._waterFilterRepository,
  });

  void call(GameLevel level) => _saveRepository.addSave(
    GameSave(
      level: level,
      location: _locationRepository.location,
      savedAt: DateTime.now(),
      day: _dayRepository.day,
      stats: _playerRepository.stats,
      materials: _materialRepository.stocks,
      inventory: _inventoryRepository.stacks,
      pickups: _pickupRepository.pickups,
      pollution: _pollutionRepository.pollution,
      constructions: _constructionRepository.built,
      stations: _stationRepository.built,
      sunBottle: _sunSpotRepository.bottle,
      campfireUses: _campfireRepository.uses,
      compostPit: _compostRepository.pit,
      fridge: _fridgeRepository.fridge,
      gardenBed: _gardenBedRepository.bed,
      mushroomFarm: _mushroomFarmRepository.farm,
      myceliumPatch: _myceliumRepository.patch,
      shelters: _shelterRepository.shelters,
      goalCounts: _goalCountRepository.counts,
      filterBottles: _waterFilterRepository.bottles,
      meals: _mealRepository.meals,
    ),
  );
}
