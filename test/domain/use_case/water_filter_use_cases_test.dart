import 'package:data/water_filter/repository/water_filter_repository_impl.dart';
import 'package:domain/book/model/book_record.dart';
import 'package:domain/dialogue/model/hero_reaction.dart';
import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/inventory/model/water_request.dart';
import 'package:domain/inventory/use_case/fill_bottle_use_case.dart';
import 'package:domain/inventory/use_case/lake_water_request_use_case.dart';
import 'package:domain/progress/model/game_level.dart';
import 'package:domain/progress/use_case/start_level_use_case.dart';
import 'package:domain/save/use_case/save_game_use_case.dart';
import 'package:domain/station/model/workbench_item.dart';
import 'package:domain/station/use_case/craft_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presentation/di/di_container.dart';
import 'package:presentation/feature/water/bloc/water_choice_bloc.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  late TestDependencies deps;
  late List<FeedbackMessage> messages;
  late List<String> lines;

  setUp(() async {
    deps = TestDependencies();
    await deps.register();
    messages = [];
    lines = [];
    final messageSubscription = deps.feedback.messageStream.listen(messages.add);
    final lineSubscription = deps.dialogue.lineStream.listen(lines.add);
    addTearDown(messageSubscription.cancel);
    addTearDown(lineSubscription.cancel);
  });

  void select(InventoryItem item) =>
      deps.selection.selectSlot(deps.inventory.stacks.indexWhere((stack) => stack.item == item));

  WaterRequest? request(InventoryItem filter) {
    select(filter);
    return diContainer.get<LakeWaterRequestUseCase>()();
  }

  void fillThrough(
    InventoryItem filter,
    GameLevel level, [
    int times = 1,
  ]) {
    for (var i = 0; i < times; i++) {
      deps.material.add(.plastic);
      final water = request(filter)?.water;
      if (water == null) {
        return;
      }
      diContainer.get<FillBottleUseCase>()(
        .plastic,
        water,
        level,
      );
    }
  }

  group(
    'clogging',
    () {
      test(
        'on level 3 the filter clogs after three bottles of filtered water',
        () async {
          deps.inventory.add(.waterFilter);

          fillThrough(
            .waterFilter,
            .level3,
            2,
          );
          expect(
            deps.waterFilter.bottles,
            2,
          );
          expect(
            deps.inventory.count(.waterFilter),
            1,
          );

          fillThrough(
            .waterFilter,
            .level3,
          );
          await pumpEventQueue();

          expect(
            deps.inventory.count(.waterFilter),
            0,
          );
          expect(
            deps.inventory.count(.cloggedWaterFilter),
            1,
          );
          expect(
            deps.inventory.count(.bottleFilteredWater),
            3,
          );
          expect(
            deps.waterFilter.bottles,
            0,
          );
          expect(
            messages.last,
            const FeedbackMessage(
              text: 'You filled a plastic bottle with filtered water\nYour water filter is clogged',
              mood: .sad,
            ),
          );
          expect(
            lines,
            [HeroReaction.filterClogged.line],
          );
        },
      );

      test(
        'only one of two filters clogs and the hero speaks only once',
        () async {
          deps.inventory
            ..add(.waterFilter)
            ..add(.waterFilter);

          fillThrough(
            .waterFilter,
            .level3,
            6,
          );
          await pumpEventQueue();

          expect(
            deps.inventory.count(.cloggedWaterFilter),
            2,
          );
          expect(
            lines,
            hasLength(1),
          );
        },
      );

      test(
        'on levels 1 and 2 the filter never clogs',
        () {
          deps.inventory.add(.waterFilter);

          for (final level in [GameLevel.level1, GameLevel.level2]) {
            fillThrough(
              .waterFilter,
              level,
              4,
            );
          }

          expect(
            deps.inventory.count(.cloggedWaterFilter),
            0,
          );
          expect(
            deps.waterFilter.bottles,
            0,
          );
        },
      );

      test(
        'a clogged filter still works but gives lake water and says why',
        () async {
          deps.inventory.add(.cloggedWaterFilter);

          expect(
            request(.cloggedWaterFilter),
            const WaterRequest(water: .lake),
          );

          fillThrough(
            .cloggedWaterFilter,
            .level3,
          );
          await pumpEventQueue();

          expect(
            deps.inventory.count(.bottleLakeWater),
            1,
          );
          expect(
            messages.last,
            const FeedbackMessage(
              text: 'You filled a plastic bottle with lake water\nThe clogged filter lets dirty water through',
              mood: .sad,
            ),
          );
          expect(
            deps.waterFilter.bottles,
            0,
          );
        },
      );

      test(
        'the water choice window fills through the filter for its level',
        () async {
          deps.inventory.add(.waterFilter);
          deps.material.add(.plastic);
          select(.waterFilter);
          final bloc = WaterChoiceBloc(level: .level3)..add(const WaterChoiceStarted(.filtered));
          addTearDown(bloc.close);
          await pumpEventQueue();

          bloc.add(const WaterChoiceBottleTapped(.plastic));
          await pumpEventQueue();

          expect(
            deps.waterFilter.bottles,
            1,
          );
        },
      );
    },
  );

  group(
    'cleaning',
    () {
      test(
        'a clogged filter, sand and charcoal on the workbench make a clean filter and a book record',
        () async {
          deps.workbench
            ..setSlot(
              0,
              const WorkbenchItem.item(.cloggedWaterFilter),
            )
            ..setSlot(
              1,
              const WorkbenchItem.material(.sand),
            )
            ..setSlot(
              2,
              const WorkbenchItem.material(.charcoal),
            );

          expect(
            diContainer.get<CraftUseCase>()(.level3),
            isTrue,
          );
          await pumpEventQueue();

          expect(
            deps.inventory.count(.waterFilter),
            1,
          );
          expect(
            deps.workbench.slots.nonNulls,
            isEmpty,
          );
          expect(
            deps.book.book.records,
            contains(BookRecord.filterCleaning),
          );
          expect(
            messages.single.text,
            'You cleaned the water filter with fresh sand and charcoal',
          );
        },
      );

      test(
        'a clogged filter without both sand and charcoal makes nothing',
        () {
          deps.workbench
            ..setSlot(
              0,
              const WorkbenchItem.item(.cloggedWaterFilter),
            )
            ..setSlot(
              1,
              const WorkbenchItem.material(.sand),
            );

          expect(
            diContainer.get<CraftUseCase>()(.level3),
            isFalse,
          );
        },
      );
    },
  );

  test(
    'a save keeps the bottles through the filter and a new level start clears them',
    () {
      final startLevel = diContainer.get<StartLevelUseCase>();
      startLevel(.level3);
      deps.inventory.add(.waterFilter);
      fillThrough(
        .waterFilter,
        .level3,
        2,
      );

      diContainer.get<SaveGameUseCase>()(.level3);
      startLevel(.level3);
      expect(
        deps.waterFilter.bottles,
        0,
      );

      deps.save.load(deps.save.saves.single);
      startLevel(.level3);
      expect(
        deps.waterFilter.bottles,
        2,
      );
    },
  );

  test(
    'WaterFilterRepositoryImpl counts bottles and resets',
    () async {
      final repository = WaterFilterRepositoryImpl();
      final changes = <int>[];
      final subscription = repository.bottlesStream.listen(changes.add);
      addTearDown(subscription.cancel);

      repository
        ..addBottle()
        ..addBottle()
        ..reset()
        ..restore(2);
      await pumpEventQueue();

      expect(
        changes,
        [1, 2, 0, 2],
      );
      expect(
        repository.bottles,
        2,
      );
    },
  );
}
