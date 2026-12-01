import 'package:domain/construction/model/construction.dart';
import 'package:domain/goal/model/counted_goal.dart';
import 'package:domain/location/model/game_location.dart';

enum GameLevel {
  level1(
    farLocation: .dump,
    days: 3,
    goals: {
      .waterFilter,
      .compostPit,
      .rocketStove,
    },
  ),
  level2(
    farLocation: .store,
    days: 4,
    goals: {
      .gardenBed,
      .mushroomFarm,
      .clayFridge,
    },
  ),
  level3(
    farLocation: .garage,
    days: 5,
    goals: {},
    countedGoals: {
      .shelter: 2,
      .lamp: 2,
      .soap: 3,
    },
  );

  final GameLocation farLocation;
  final int days;
  final Set<Construction> goals;
  final Map<CountedGoal, int> countedGoals;

  const GameLevel({
    required this.farLocation,
    required this.days,
    required this.goals,
    this.countedGoals = const {},
  });

  List<GameLocation> get locations => [.house, .forest, .lake, farLocation];

  List<GameLocation> get throwTargets => [.lake, farLocation, .forest];

  bool get hasSpoilage => this != level1;

  bool get hasAsh => this == level3;

  bool get hasCloggingFilter => this == level3;

  GameLevel? get next => index + 1 < values.length ? values[index + 1] : null;

  bool get isFinal => next == null;

  List<CountedGoal> missingCountedGoals(Map<CountedGoal, int> counts) => [
    for (final MapEntry(key: goal, value: target) in countedGoals.entries)
      if ((counts[goal] ?? 0) < target) goal,
  ];

  bool isComplete(
    Set<Construction> built,
    Map<CountedGoal, int> counts,
  ) => built.containsAll(goals) && missingCountedGoals(counts).isEmpty;
}
