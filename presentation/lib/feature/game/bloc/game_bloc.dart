import 'package:domain/day/use_case/pause_time_use_case.dart';
import 'package:domain/dialogue/use_case/read_note_use_case.dart';
import 'package:domain/fridge/use_case/water_fridge_use_case.dart';
import 'package:domain/inventory/model/water_kind.dart';
import 'package:domain/inventory/model/water_request.dart';
import 'package:domain/inventory/use_case/fill_bottle_use_case.dart';
import 'package:domain/inventory/use_case/lake_water_request_use_case.dart';
import 'package:domain/location/model/game_location.dart';
import 'package:domain/location/repository/location_repository.dart';
import 'package:domain/location/use_case/travel_use_case.dart';
import 'package:domain/mushroom/use_case/soak_cardboard_use_case.dart';
import 'package:domain/pollution/repository/pollution_repository.dart';
import 'package:domain/progress/model/game_level.dart';
import 'package:domain/soap/use_case/soak_ash_use_case.dart';
import 'package:domain/station/model/station.dart';
import 'package:domain/station/use_case/place_station_use_case.dart';
import 'package:domain/station/use_case/return_station_items_use_case.dart';
import 'package:domain/station/use_case/station_choices_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:presentation/di/di_container.dart';

part 'game_event.dart';
part 'game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  final GameLevel _level;
  final FillBottleUseCase _fillBottleUseCase;
  final LakeWaterRequestUseCase _lakeWaterRequestUseCase;
  final LocationRepository _locationRepository;
  final PauseTimeUseCase _pauseTimeUseCase;
  final PlaceStationUseCase _placeStationUseCase;
  final PollutionRepository _pollutionRepository;
  final ReadNoteUseCase _readNoteUseCase;
  final ReturnStationItemsUseCase _returnStationItemsUseCase;
  final SoakAshUseCase _soakAshUseCase;
  final SoakCardboardUseCase _soakCardboardUseCase;
  final StationChoicesUseCase _stationChoicesUseCase;
  final TravelUseCase _travelUseCase;
  final WaterFridgeUseCase _waterFridgeUseCase;

  GameBloc({required this._level})
    : _fillBottleUseCase = diContainer.get(),
      _lakeWaterRequestUseCase = diContainer.get(),
      _locationRepository = diContainer.get(),
      _pauseTimeUseCase = diContainer.get(),
      _placeStationUseCase = diContainer.get(),
      _pollutionRepository = diContainer.get(),
      _readNoteUseCase = diContainer.get(),
      _returnStationItemsUseCase = diContainer.get(),
      _soakAshUseCase = diContainer.get(),
      _soakCardboardUseCase = diContainer.get(),
      _stationChoicesUseCase = diContainer.get(),
      _travelUseCase = diContainer.get(),
      _waterFridgeUseCase = diContainer.get(),
      super(GameState(location: diContainer.get<LocationRepository>().location)) {
    on<GameStarted>(_onStarted);
    on<GameMapTapped>(_onMapTapped);
    on<GameMapClosed>(_onMapClosed);
    on<GameLocationSelected>(_onLocationSelected);
    on<GameLakeWaterTapped>(_onLakeWaterTapped);
    on<GameWaterChoiceClosed>((event, emit) => emit(state.copyWith(waterChoice: () => null)));
    on<GameLocationTapped>(_onLocationTapped);
    on<GameBuildClosed>((event, emit) => emit(state.copyWith(isBuildOpen: false)));
    on<GameStationTapped>(_onStationTapped);
    on<GameFireClosed>(_onFireClosed);
    on<GameWorkbenchClosed>(_onWorkbenchClosed);
    on<GameFridgeClosed>((event, emit) => emit(state.copyWith(isFridgeOpen: false)));
    on<GameBookTapped>((event, emit) => emit(state.copyWith(isBookOpen: true)));
    on<GameBookClosed>((event, emit) => emit(state.copyWith(isBookOpen: false)));
    on<GameNoteTapped>((event, emit) => emit(state.copyWith(isNoteOpen: true)));
    on<GameNoteClosed>(_onNoteClosed);
  }

  Future<void> _onStarted(
    GameStarted event,
    Emitter<GameState> emit,
  ) {
    emit(
      state.copyWith(
        location: _locationRepository.location,
        isSoilPolluted: _pollutionRepository.pollution.isSoilPolluted,
      ),
    );
    return Future.wait([
      emit.forEach(
        _locationRepository.locationStream,
        onData: (location) => state.copyWith(location: location),
      ),
      emit.forEach(
        _pollutionRepository.pollutionStream,
        onData: (pollution) => state.copyWith(isSoilPolluted: pollution.isSoilPolluted),
      ),
    ]);
  }

  void _onLocationSelected(
    GameLocationSelected event,
    Emitter<GameState> emit,
  ) {
    if (state.isTraveling) {
      return;
    }
    _travelUseCase(event.location);
    emit(
      state.copyWith(
        location: _locationRepository.location,
        isTraveling: true,
      ),
    );
  }

  void _onMapClosed(
    GameMapClosed event,
    Emitter<GameState> emit,
  ) {
    _pauseTimeUseCase(false);
    emit(
      state.copyWith(
        isMapOpen: false,
        isTraveling: false,
      ),
    );
  }

  void _onMapTapped(
    GameMapTapped event,
    Emitter<GameState> emit,
  ) {
    _pauseTimeUseCase(true);
    emit(state.copyWith(isMapOpen: true));
  }

  void _onLocationTapped(
    GameLocationTapped event,
    Emitter<GameState> emit,
  ) {
    if (_placeStationUseCase()) {
      return;
    }
    emit(state.copyWith(isBuildOpen: _stationChoicesUseCase().isNotEmpty));
  }

  void _onLakeWaterTapped(
    GameLakeWaterTapped event,
    Emitter<GameState> emit,
  ) {
    if (_soakCardboardUseCase() || _soakAshUseCase()) {
      return;
    }
    switch (_lakeWaterRequestUseCase()) {
      case WaterRequest(:final water, :final bottle?):
        _fillBottleUseCase(
          bottle,
          water,
          _level,
        );
      case WaterRequest(:final water):
        emit(state.copyWith(waterChoice: () => water));
      case null:
        return;
    }
  }

  void _onNoteClosed(
    GameNoteClosed event,
    Emitter<GameState> emit,
  ) {
    emit(state.copyWith(isNoteOpen: false));
    _readNoteUseCase();
  }

  void _onFireClosed(
    GameFireClosed event,
    Emitter<GameState> emit,
  ) {
    _returnStationItemsUseCase();
    emit(state.copyWith(fireStation: () => null));
  }

  void _onWorkbenchClosed(
    GameWorkbenchClosed event,
    Emitter<GameState> emit,
  ) {
    _returnStationItemsUseCase();
    emit(state.copyWith(isWorkbenchOpen: false));
  }

  void _onStationTapped(
    GameStationTapped event,
    Emitter<GameState> emit,
  ) => switch (event.station) {
    .campfire || .rocketStove => emit(state.copyWith(fireStation: () => event.station)),
    .workbench => emit(state.copyWith(isWorkbenchOpen: true)),
    .clayFridge => _onFridgeTapped(emit),
  };

  void _onFridgeTapped(Emitter<GameState> emit) {
    if (_waterFridgeUseCase()) {
      return;
    }
    emit(state.copyWith(isFridgeOpen: true));
  }
}
