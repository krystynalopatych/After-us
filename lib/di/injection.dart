import 'package:after_us_game/di/use_case_injection.dart';
import 'package:data/app/repository/app_repository_impl.dart';
import 'package:data/book/repository/book_repository_impl.dart';
import 'package:data/character/repository/character_repository_impl.dart';
import 'package:data/compost/repository/compost_repository_impl.dart';
import 'package:data/construction/repository/construction_repository_impl.dart';
import 'package:data/day/repository/clock_repository_impl.dart';
import 'package:data/day/repository/day_repository_impl.dart';
import 'package:data/dialogue/repository/dialogue_repository_impl.dart';
import 'package:data/dialogue/repository/hero_reaction_repository_impl.dart';
import 'package:data/feedback/repository/feedback_repository_impl.dart';
import 'package:data/fridge/repository/fridge_repository_impl.dart';
import 'package:data/garden/repository/garden_bed_repository_impl.dart';
import 'package:data/goal/repository/goal_count_repository_impl.dart';
import 'package:data/inventory/repository/inventory_repository_impl.dart';
import 'package:data/location/repository/location_repository_impl.dart';
import 'package:data/material/repository/material_repository_impl.dart';
import 'package:data/mushroom/repository/mushroom_farm_repository_impl.dart';
import 'package:data/mycelium/repository/mycelium_repository_impl.dart';
import 'package:data/pickup/repository/pickup_repository_impl.dart';
import 'package:data/pickup/repository/pickup_hint_repository_impl.dart';
import 'package:data/player/repository/meal_repository_impl.dart';
import 'package:data/player/repository/player_repository_impl.dart';
import 'package:data/pollution/repository/pollution_repository_impl.dart';
import 'package:data/progress/repository/carry_over_repository_impl.dart';
import 'package:data/progress/repository/progress_repository_impl.dart';
import 'package:data/save/repository/save_repository_impl.dart';
import 'package:data/selection/repository/selection_repository_impl.dart';
import 'package:data/shelter/repository/shelter_repository_impl.dart';
import 'package:data/sound/repository/sound_repository_impl.dart';
import 'package:data/station/repository/campfire_repository_impl.dart';
import 'package:data/station/repository/fire_repository_impl.dart';
import 'package:data/station/repository/station_repository_impl.dart';
import 'package:data/station/repository/workbench_repository_impl.dart';
import 'package:data/sun_spot/repository/sun_spot_repository_impl.dart';
import 'package:data/time_speed/repository/time_speed_repository_impl.dart';
import 'package:data/time_speed/repository/time_speed_ticker_repository_impl.dart';
import 'package:data/water_filter/repository/water_filter_repository_impl.dart';
import 'package:domain/app/repository/app_repository.dart';
import 'package:domain/book/repository/book_repository.dart';
import 'package:domain/character/repository/character_repository.dart';
import 'package:domain/compost/repository/compost_repository.dart';
import 'package:domain/construction/repository/construction_repository.dart';
import 'package:domain/day/repository/clock_repository.dart';
import 'package:domain/day/repository/day_repository.dart';
import 'package:domain/day/repository/ticker_repository.dart';
import 'package:domain/dialogue/repository/dialogue_repository.dart';
import 'package:domain/dialogue/repository/hero_reaction_repository.dart';
import 'package:domain/feedback/repository/feedback_repository.dart';
import 'package:domain/fridge/repository/fridge_repository.dart';
import 'package:domain/garden/repository/garden_bed_repository.dart';
import 'package:domain/goal/repository/goal_count_repository.dart';
import 'package:domain/inventory/repository/inventory_repository.dart';
import 'package:domain/location/repository/location_repository.dart';
import 'package:domain/material/repository/material_repository.dart';
import 'package:domain/mushroom/repository/mushroom_farm_repository.dart';
import 'package:domain/mycelium/repository/mycelium_repository.dart';
import 'package:domain/pickup/repository/pickup_hint_repository.dart';
import 'package:domain/pickup/repository/pickup_repository.dart';
import 'package:domain/player/repository/meal_repository.dart';
import 'package:domain/player/repository/player_repository.dart';
import 'package:domain/pollution/repository/pollution_repository.dart';
import 'package:domain/progress/repository/carry_over_repository.dart';
import 'package:domain/progress/repository/progress_repository.dart';
import 'package:domain/save/repository/save_repository.dart';
import 'package:domain/selection/repository/selection_repository.dart';
import 'package:domain/shelter/repository/shelter_repository.dart';
import 'package:domain/sound/repository/sound_repository.dart';
import 'package:domain/station/repository/campfire_repository.dart';
import 'package:domain/station/repository/fire_repository.dart';
import 'package:domain/station/repository/station_repository.dart';
import 'package:domain/station/repository/workbench_repository.dart';
import 'package:domain/sun_spot/repository/sun_spot_repository.dart';
import 'package:domain/time_speed/repository/time_speed_repository.dart';
import 'package:domain/water_filter/repository/water_filter_repository.dart';
import 'package:presentation/di/di_container.dart';
import 'package:presentation/feature/app/bloc/app_bloc.dart';

AppBloc createAppBloc() => AppBloc();

void registerDependencies() {
  final timeSpeedRepository = TimeSpeedRepositoryImpl();
  diContainer
    ..registerSingleton<AppRepository>(AppRepositoryImpl())
    ..registerSingleton<BookRepository>(BookRepositoryImpl())
    ..registerSingleton<CampfireRepository>(CampfireRepositoryImpl())
    ..registerSingleton<CarryOverRepository>(CarryOverRepositoryImpl())
    ..registerSingleton<CharacterRepository>(CharacterRepositoryImpl())
    ..registerSingleton<ClockRepository>(ClockRepositoryImpl())
    ..registerSingleton<CompostRepository>(CompostRepositoryImpl())
    ..registerSingleton<ConstructionRepository>(ConstructionRepositoryImpl())
    ..registerSingleton<DayRepository>(DayRepositoryImpl())
    ..registerSingleton<DialogueRepository>(DialogueRepositoryImpl())
    ..registerSingleton<FeedbackRepository>(FeedbackRepositoryImpl())
    ..registerSingleton<FireRepository>(FireRepositoryImpl())
    ..registerSingleton<FridgeRepository>(FridgeRepositoryImpl())
    ..registerSingleton<GardenBedRepository>(GardenBedRepositoryImpl())
    ..registerSingleton<GoalCountRepository>(GoalCountRepositoryImpl())
    ..registerSingleton<HeroReactionRepository>(HeroReactionRepositoryImpl())
    ..registerSingleton<InventoryRepository>(InventoryRepositoryImpl())
    ..registerSingleton<LocationRepository>(LocationRepositoryImpl())
    ..registerSingleton<MaterialRepository>(MaterialRepositoryImpl())
    ..registerSingleton<MealRepository>(MealRepositoryImpl())
    ..registerSingleton<MushroomFarmRepository>(MushroomFarmRepositoryImpl())
    ..registerSingleton<MyceliumRepository>(MyceliumRepositoryImpl())
    ..registerSingleton<PickupHintRepository>(PickupHintRepositoryImpl())
    ..registerSingleton<PickupRepository>(PickupRepositoryImpl())
    ..registerSingleton<PlayerRepository>(PlayerRepositoryImpl())
    ..registerSingleton<PollutionRepository>(PollutionRepositoryImpl())
    ..registerSingleton<ProgressRepository>(ProgressRepositoryImpl())
    ..registerSingleton<SaveRepository>(SaveRepositoryImpl())
    ..registerSingleton<SelectionRepository>(SelectionRepositoryImpl())
    ..registerSingleton<ShelterRepository>(ShelterRepositoryImpl())
    ..registerSingleton<SoundRepository>(SoundRepositoryImpl())
    ..registerSingleton<StationRepository>(StationRepositoryImpl())
    ..registerSingleton<SunSpotRepository>(SunSpotRepositoryImpl())
    ..registerSingleton<TickerRepository>(TimeSpeedTickerRepositoryImpl(timeSpeedRepository))
    ..registerSingleton<TimeSpeedRepository>(timeSpeedRepository)
    ..registerSingleton<WaterFilterRepository>(WaterFilterRepositoryImpl())
    ..registerSingleton<WorkbenchRepository>(WorkbenchRepositoryImpl());
  registerUseCases();
}
