part of 'campfire_bloc.dart';

enum CampfireStep {
  empty,
  fuel,
  cooking,
  done,
}

final class CampfireState extends Equatable {
  final Station station;
  final GameLevel level;
  final CampfireStep step;
  final CampfireRecipe? recipe;
  final CampfireFuel? fuel;

  const CampfireState({
    this.station = .campfire,
    this.level = .level1,
    this.step = .empty,
    this.recipe,
    this.fuel,
  });

  CampfireState copyWith({
    Station? station,
    GameLevel? level,
    CampfireStep? step,
    CampfireRecipe? Function()? recipe,
    CampfireFuel? Function()? fuel,
  }) => CampfireState(
    station: station ?? this.station,
    level: level ?? this.level,
    step: step ?? this.step,
    recipe: recipe != null ? recipe() : this.recipe,
    fuel: fuel != null ? fuel() : this.fuel,
  );

  @override
  List<Object?> get props => [station, level, step, recipe, fuel];
}
