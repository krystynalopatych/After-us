import 'package:domain/book/model/book_record.dart';
import 'package:domain/dialogue/model/hero_reaction.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/material/model/game_material.dart';
import 'package:domain/player/model/player_stats.dart';
import 'package:domain/soap/use_case/soak_ash_use_case.dart';
import 'package:domain/soap/use_case/wash_with_soap_use_case.dart';
import 'package:domain/station/model/campfire_recipe.dart';
import 'package:domain/station/model/workbench_item.dart';
import 'package:domain/station/use_case/campfire_recipe_use_case.dart';
import 'package:domain/station/use_case/cook_on_campfire_use_case.dart';
import 'package:domain/station/use_case/craft_use_case.dart';
import 'package:domain/station/use_case/return_station_items_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presentation/di/di_container.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  late TestDependencies deps;

  setUp(() async {
    deps = TestDependencies();
    await deps.register();
  });

  void onBench(List<WorkbenchItem?> items) {
    for (final (index, item) in items.indexed) {
      deps.workbench.setSlot(
        index,
        item,
      );
    }
  }

  void addMaterial(
    GameMaterial material,
    int count,
  ) {
    for (var i = 0; i < count; i++) {
      deps.material.add(material);
    }
  }

  group(
    'workbench',
    () {
      test(
        'two plastic make an eco-brick on level 3 and a greenhouse before it',
        () {
          final craft = diContainer.get<CraftUseCase>();
          onBench(const [WorkbenchItem.material(.plastic), WorkbenchItem.material(.plastic)]);
          craft(.level3);
          onBench(const [WorkbenchItem.material(.plastic), WorkbenchItem.material(.plastic)]);
          craft(.level2);

          expect(
            deps.inventory.count(InventoryItem.ecoBrick),
            1,
          );
          expect(
            deps.inventory.count(InventoryItem.greenhouse),
            1,
          );
          expect(
            deps.book.book.records,
            contains(BookRecord.ecoBrick),
          );
        },
      );

      test(
        'plastic, chlorine and clean water make a Moser lamp',
        () {
          onBench(
            const [
              WorkbenchItem.material(.plastic),
              WorkbenchItem.material(.chlorine),
              WorkbenchItem.item(.cleanWater),
            ],
          );

          expect(
            diContainer.get<CraftUseCase>()(.level3),
            isTrue,
          );
          expect(
            deps.inventory.count(InventoryItem.moserLamp),
            1,
          );
          expect(
            deps.book.book.records,
            [BookRecord.moserLamp],
          );
        },
      );

      test(
        'lake water does not make a Moser lamp',
        () {
          onBench(
            const [
              WorkbenchItem.material(.plastic),
              WorkbenchItem.material(.chlorine),
              WorkbenchItem.item(.bottleLakeWater),
            ],
          );

          expect(
            diContainer.get<CraftUseCase>()(.level3),
            isFalse,
          );
        },
      );

      test(
        'ash and a bottle of lake water make lye and give the bottle back',
        () {
          onBench(
            const [
              WorkbenchItem.material(.ash),
              WorkbenchItem.item(.bottleLakeWater),
            ],
          );

          expect(
            diContainer.get<CraftUseCase>()(.level3),
            isTrue,
          );
          expect(
            deps.inventory.count(InventoryItem.lye),
            1,
          );
          expect(
            deps.material.count(.plastic),
            1,
          );
          expect(
            deps.book.book.records,
            [BookRecord.lye],
          );
        },
      );

      test(
        'taking electronics apart gives metal and costs health',
        () {
          onBench(const [WorkbenchItem.item(.electronics)]);

          expect(
            diContainer.get<CraftUseCase>()(.level3),
            isTrue,
          );
          expect(
            deps.material.count(.metal),
            1,
          );
          expect(
            deps.player.stats.health,
            PlayerStats.maxHealth - 10,
          );
          expect(
            deps.workbench.slots.nonNulls,
            isEmpty,
          );
        },
      );
    },
  );

  group(
    'lake',
    () {
      test(
        'selected ash soaked in the lake becomes lye',
        () {
          addMaterial(
            .ash,
            2,
          );
          deps.selection.selectMaterial(.ash);

          expect(
            diContainer.get<SoakAshUseCase>()(),
            isTrue,
          );
          expect(
            deps.inventory.count(InventoryItem.lye),
            1,
          );
          expect(
            deps.material.count(.ash),
            1,
          );
          expect(
            deps.book.book.records,
            [BookRecord.lye],
          );
        },
      );

      test(
        'without ash selected the lake tap is not about lye',
        () {
          addMaterial(
            .ash,
            1,
          );

          expect(
            diContainer.get<SoakAshUseCase>()(),
            isFalse,
          );
        },
      );
    },
  );

  group(
    'fire',
    () {
      test(
        'lye with oil boils into soap and burnt wood leaves ash on level 3',
        () {
          deps.inventory
            ..add(.cookingPot)
            ..add(.lye);
          addMaterial(
            .oil,
            1,
          );
          addMaterial(
            .wood,
            1,
          );
          deps.selection.selectSlot(1);

          final recipe = diContainer.get<CampfireRecipeUseCase>()(.campfire);

          expect(
            recipe,
            CampfireRecipe.makeSoap,
          );
          expect(
            deps.material.count(.oil),
            0,
          );
          expect(
            diContainer.get<CookOnCampfireUseCase>()(
              .makeSoap,
              .wood,
              .campfire,
              .level3,
            ),
            isTrue,
          );
          expect(
            deps.inventory.count(InventoryItem.soap),
            1,
          );
          expect(
            deps.material.count(.ash),
            1,
          );
          expect(
            deps.book.book.records,
            [BookRecord.soap, BookRecord.ash],
          );
        },
      );

      test(
        'burnt wood leaves no ash before level 3',
        () {
          addMaterial(
            .wood,
            2,
          );
          deps.fire.load(.makeCharcoal);
          diContainer.get<CookOnCampfireUseCase>()(
            .makeCharcoal,
            .wood,
            .campfire,
            .level2,
          );

          expect(
            deps.material.count(.ash),
            0,
          );
        },
      );

      test(
        'oil alone is not a fire recipe',
        () {
          expect(
            CampfireRecipe.fromMaterial(.oil),
            isNull,
          );
        },
      );

      test(
        'closing the fire gives back both the lye and the oil',
        () {
          deps.fire.load(.makeSoap);
          diContainer.get<ReturnStationItemsUseCase>()();

          expect(
            deps.inventory.count(InventoryItem.lye),
            1,
          );
          expect(
            deps.material.count(.oil),
            1,
          );
        },
      );
    },
  );

  group(
    'soap',
    () {
      test(
        'washing with soap uses it up and restores 15 health',
        () {
          deps.player.setStats(const PlayerStats.initial().copyWith(health: 50));
          deps.inventory.add(.soap);
          deps.selection.selectSlot(0);

          expect(
            diContainer.get<WashWithSoapUseCase>()(0),
            isTrue,
          );
          expect(
            deps.player.stats.health,
            65,
          );
          expect(
            deps.inventory.count(InventoryItem.soap),
            0,
          );
        },
      );

      test(
        'the hero speaks the first time soap is made and the first time it is used',
        () async {
          final lines = <String>[];
          final subscription = deps.dialogue.lineStream.listen(lines.add);
          addTearDown(subscription.cancel);
          final cook = diContainer.get<CookOnCampfireUseCase>();
          final wash = diContainer.get<WashWithSoapUseCase>();
          addMaterial(
            .wood,
            2,
          );
          for (var i = 0; i < 2; i++) {
            deps.fire.load(.makeSoap);
            cook(
              .makeSoap,
              .wood,
              .campfire,
              .level3,
            );
          }
          wash(0);
          wash(0);
          await pumpEventQueue();

          expect(
            lines,
            [
              HeroReaction.soapMade.line,
              HeroReaction.soapWashed.line,
            ],
          );
        },
      );

      test(
        'only soap can be washed with',
        () {
          deps.inventory.add(.berries);

          expect(
            diContainer.get<WashWithSoapUseCase>()(0),
            isFalse,
          );
        },
      );
    },
  );
}
