import 'package:data/goal/repository/goal_count_repository_impl.dart';
import 'package:domain/day/model/game_day.dart';
import 'package:domain/day/model/level_outcome.dart';
import 'package:domain/day/use_case/pass_second_use_case.dart';
import 'package:domain/goal/model/counted_goal.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/progress/model/game_level.dart';
import 'package:domain/progress/use_case/start_level_use_case.dart';
import 'package:domain/save/use_case/save_game_use_case.dart';
import 'package:domain/shelter/model/shelter.dart';
import 'package:domain/shelter/use_case/build_shelter_use_case.dart';
import 'package:domain/station/use_case/cook_on_campfire_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presentation/di/di_container.dart';
import 'package:presentation/feature/goal/bloc/goal_bloc.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  late TestDependencies deps;

  setUp(() async {
    deps = TestDependencies();
    await deps.register();
  });

  void cookSoap() {
    deps.material.add(.wood);
    deps.fire.load(.makeSoap);
    diContainer.get<CookOnCampfireUseCase>()(
      .makeSoap,
      .wood,
      .campfire,
      .level3,
    );
  }

  void finishLastDay() {
    deps.day.setDay(
      const GameDay(
        number: 5,
        seconds: GameDay.secondsPerDay - 1,
      ),
    );
    diContainer.get<PassSecondUseCase>()(.level3);
  }

  void reachGoals() {
    deps.goalCount
      ..add(.shelter)
      ..add(.shelter)
      ..add(.lamp)
      ..add(.lamp);
    for (var i = 0; i < 3; i++) {
      deps.goalCount.add(.soap);
    }
  }

  group(
    'GameLevel',
    () {
      test(
        'levels 1 and 2 need only their constructions',
        () {
          for (final level in [GameLevel.level1, GameLevel.level2]) {
            expect(
              level.countedGoals,
              isEmpty,
            );
            expect(
              level.isComplete(
                level.goals,
                const {},
              ),
              isTrue,
            );
          }
        },
      );

      test(
        'level 3 needs two shelters and three soaps and is the final level',
        () {
          expect(
            GameLevel.level3.countedGoals,
            const {CountedGoal.shelter: 2, CountedGoal.lamp: 2, CountedGoal.soap: 3},
          );
          expect(
            GameLevel.level3.isComplete(
              const {},
              const {CountedGoal.shelter: 2, CountedGoal.lamp: 2, CountedGoal.soap: 2},
            ),
            isFalse,
          );
          expect(
            GameLevel.level3.missingCountedGoals(const {
              CountedGoal.shelter: 2,
              CountedGoal.lamp: 2,
              CountedGoal.soap: 2,
            }),
            const [CountedGoal.soap],
          );
          expect(
            GameLevel.level3.isComplete(
              const {},
              const {CountedGoal.shelter: 2, CountedGoal.lamp: 2, CountedGoal.soap: 4},
            ),
            isTrue,
          );
          expect(
            GameLevel.values.where((level) => level.isFinal),
            const [GameLevel.level3],
          );
        },
      );
    },
  );

  group(
    'counting',
    () {
      test(
        'every cooked soap counts even after it is used',
        () {
          cookSoap();
          cookSoap();
          deps.inventory.remove(.soap);

          expect(
            deps.goalCount.counts[CountedGoal.soap],
            2,
          );
        },
      );

      test(
        'a shelter counts once its roof is on and the lamp counts once it goes in',
        () {
          final build = diContainer.get<BuildShelterUseCase>();
          void selectAndBuild(InventoryItem item) {
            deps.inventory.add(item);
            deps.selection.selectSlot(deps.inventory.stacks.indexWhere((stack) => stack.item == item));
            build(0);
          }

          deps.shelter.restore(const [Shelter(parts: 4), Shelter.empty()]);
          selectAndBuild(.myceliumBlock);
          expect(
            deps.goalCount.counts,
            const {CountedGoal.shelter: 1},
          );

          selectAndBuild(.moserLamp);
          build(0);
          expect(
            deps.goalCount.counts,
            const {CountedGoal.shelter: 1, CountedGoal.lamp: 1},
          );
        },
      );
    },
  );

  group(
    'the end of level 3',
    () {
      test(
        'wins with two shelters and three soaps',
        () {
          reachGoals();
          finishLastDay();

          expect(
            deps.day.outcome,
            LevelOutcome.won,
          );
        },
      );

      test(
        'has no time left when one lamp is missing',
        () {
          deps.goalCount
            ..add(.shelter)
            ..add(.shelter)
            ..add(.lamp)
            ..add(.soap)
            ..add(.soap)
            ..add(.soap);
          finishLastDay();

          expect(
            deps.day.outcome,
            LevelOutcome.noTimeLeft,
          );
        },
      );
    },
  );

  test(
    'a save keeps the counters and a new level start clears them',
    () {
      final startLevel = diContainer.get<StartLevelUseCase>();
      startLevel(.level3);
      cookSoap();

      diContainer.get<SaveGameUseCase>()(.level3);
      startLevel(.level3);
      expect(
        deps.goalCount.counts,
        isEmpty,
      );

      deps.save.load(deps.save.saves.single);
      startLevel(.level3);
      expect(
        deps.goalCount.counts,
        const {CountedGoal.soap: 1},
      );
    },
  );

  test(
    'GoalCountRepositoryImpl counts each goal and resets',
    () async {
      final repository = GoalCountRepositoryImpl();
      final changes = <Map<CountedGoal, int>>[];
      final subscription = repository.countsStream.listen(changes.add);
      addTearDown(subscription.cancel);

      repository
        ..add(.soap)
        ..add(.soap)
        ..add(.shelter);
      expect(
        repository.counts,
        const {CountedGoal.soap: 2, CountedGoal.shelter: 1},
      );

      repository.reset();
      await pumpEventQueue();
      expect(
        repository.counts,
        isEmpty,
      );
      expect(
        changes,
        hasLength(4),
      );
    },
  );

  test(
    'GoalBloc follows the counters',
    () async {
      final bloc = GoalBloc()..add(const GoalStarted());
      addTearDown(bloc.close);
      await pumpEventQueue();

      deps.goalCount.add(.soap);
      await pumpEventQueue();

      expect(
        bloc.state.counts,
        const {CountedGoal.soap: 1},
      );
    },
  );
}
