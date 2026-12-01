import 'package:domain/dialogue/model/hero_reaction.dart';
import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/station/model/campfire_fuel.dart';
import 'package:domain/station/model/campfire_recipe.dart';
import 'package:domain/station/model/station.dart';
import 'package:domain/station/use_case/campfire_fuel_use_case.dart';
import 'package:domain/station/use_case/campfire_recipe_use_case.dart';
import 'package:domain/station/use_case/cook_on_campfire_use_case.dart';
import 'package:domain/station/use_case/return_station_items_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  late TestDependencies deps;
  late CampfireRecipeUseCase campfireRecipe;
  late CampfireFuelUseCase campfireFuel;
  late CookOnCampfireUseCase cookOnCampfire;
  late List<FeedbackMessage> messages;

  setUp(() {
    deps = TestDependencies();
    campfireRecipe = CampfireRecipeUseCase(
      feedbackRepository: deps.feedback,
      fireRepository: deps.fire,
      inventoryRepository: deps.inventory,
      materialRepository: deps.material,
      selectionRepository: deps.selection,
    );
    campfireFuel = CampfireFuelUseCase(
      feedbackRepository: deps.feedback,
      materialRepository: deps.material,
      selectionRepository: deps.selection,
    );
    cookOnCampfire = CookOnCampfireUseCase(
      bookRepository: deps.book,
      campfireRepository: deps.campfire,
      dayRepository: deps.day,
      fireRepository: deps.fire,
      dialogueRepository: deps.dialogue,
      feedbackRepository: deps.feedback,
      goalCountRepository: deps.goalCount,
      heroReactionRepository: deps.heroReaction,
      inventoryRepository: deps.inventory,
      materialRepository: deps.material,
      pollutionRepository: deps.pollution,
      selectionRepository: deps.selection,
      soundRepository: deps.sound,
    );
    messages = [];
    final subscription = deps.feedback.messageStream.listen(messages.add);
    addTearDown(subscription.cancel);
  });

  void addWood(int count) {
    for (var i = 0; i < count; i++) {
      deps.material.add(.wood);
    }
  }

  bool cook(
    CampfireRecipe recipe,
    CampfireFuel fuel,
    Station station,
  ) {
    final isLoaded = switch (recipe) {
      CampfireRecipe(:final input?) => deps.inventory.remove(input),
      CampfireRecipe(:final material?, :final materialCount) => deps.material.remove(
        material,
        materialCount,
      ),
      _ => false,
    };
    if (isLoaded) {
      deps.fire.load(recipe);
    }
    return cookOnCampfire(
      recipe,
      fuel,
      station,
      .level1,
    );
  }

  group(
    'CampfireRecipeUseCase',
    () {
      test(
        'finds nothing and says nothing without a selection',
        () async {
          expect(
            campfireRecipe(.campfire),
            isNull,
          );
          await pumpEventQueue();
          expect(
            messages,
            isEmpty,
          );
        },
      );

      test(
        'refuses an item that cannot go into the fire',
        () async {
          deps.inventory
            ..add(.cookingPot)
            ..add(.berries);
          deps.selection.selectSlot(1);

          expect(
            campfireRecipe(.campfire),
            isNull,
          );
          await pumpEventQueue();
          expect(
            messages.single.text,
            "You can't use this here",
          );
        },
      );

      test(
        'refuses a material that cannot go into the fire',
        () async {
          deps.inventory.add(.cookingPot);
          deps.material.add(.sand);
          deps.selection.selectMaterial(.sand);

          expect(
            campfireRecipe(.campfire),
            isNull,
          );
          await pumpEventQueue();
          expect(
            messages.single.text,
            "You can't use this here",
          );
        },
      );

      test(
        'needs a cooking pot',
        () async {
          deps.inventory.add(.sodisLakeWater);
          deps.selection.selectSlot(0);

          expect(
            campfireRecipe(.campfire),
            isNull,
          );
          await pumpEventQueue();
          expect(
            messages.single.text,
            'You need a cooking pot',
          );
        },
      );

      test(
        'needs room for the results',
        () async {
          for (var i = 0; i < 50; i++) {
            deps.inventory.add(.berries);
          }
          deps.inventory
            ..add(.cookingPot)
            ..add(.sodisLakeWater)
            ..add(.sodisLakeWater);
          deps.selection.selectSlot(11);

          expect(
            campfireRecipe(.campfire),
            isNull,
          );
          await pumpEventQueue();
          expect(
            messages.single.text,
            'Your inventory is full',
          );
        },
      );

      test(
        'finds the recipe, clears the selection and asks for fuel',
        () async {
          deps.inventory
            ..add(.cookingPot)
            ..add(.sodisLakeWater);
          deps.selection.selectSlot(1);

          expect(
            campfireRecipe(.campfire),
            CampfireRecipe.boilSodisLakeWater,
          );
          expect(
            deps.selection.selection.slot,
            isNull,
          );
          await pumpEventQueue();
          expect(
            messages.single,
            const FeedbackMessage(text: 'Click on an item to use for starting a fire'),
          );
        },
      );

      test(
        'finds the recipe for cattail roots and wood',
        () {
          deps.inventory
            ..add(.cookingPot)
            ..add(.cattailRoot);
          addWood(1);

          deps.selection.selectSlot(1);
          expect(
            campfireRecipe(.campfire),
            CampfireRecipe.cookCattailRoot,
          );

          deps.selection.selectMaterial(.wood);
          expect(
            campfireRecipe(.campfire),
            CampfireRecipe.makeCharcoal,
          );
        },
      );
    },
  );

  group(
    'CampfireFuelUseCase',
    () {
      test(
        'accepts wood, plastic, cloth and cardboard',
        () {
          for (final fuel in CampfireFuel.values) {
            deps.material.add(fuel.material);

            expect(
              campfireFuel(
                .boilSodisLakeWater,
                fuel.material,
              ),
              fuel,
            );
          }
        },
      );

      test(
        'refuses a material that does not burn',
        () async {
          deps.material.add(.sand);
          deps.selection.selectMaterial(.sand);

          expect(
            campfireFuel(
              .boilSodisLakeWater,
              .sand,
            ),
            isNull,
          );
          expect(
            deps.selection.selection.material,
            isNull,
          );
          await pumpEventQueue();
          expect(
            messages.single.text,
            "You can't start a fire with this",
          );
        },
      );

      test(
        'the fuel needs its own wood after the pot took one',
        () async {
          expect(
            campfireFuel(
              .makeCharcoal,
              .wood,
            ),
            isNull,
          );
          await pumpEventQueue();
          expect(
            messages.single.text,
            'You need 1 wood for this',
          );

          addWood(1);
          expect(
            campfireFuel(
              .makeCharcoal,
              .wood,
            ),
            CampfireFuel.wood,
          );
        },
      );
    },
  );

  group(
    'CookOnCampfireUseCase',
    () {
      test(
        'boils one lake water into two clean water with one wood',
        () async {
          deps.inventory
            ..add(.cookingPot)
            ..add(.sodisLakeWater);
          addWood(2);

          expect(
            cook(
              .boilSodisLakeWater,
              .wood,
              .campfire,
            ),
            isTrue,
          );
          expect(
            deps.inventory.count(.sodisLakeWater),
            0,
          );
          expect(
            deps.inventory.count(.cleanWater),
            2,
          );
          expect(
            deps.inventory.count(.cookingPot),
            1,
          );
          expect(
            deps.material.count(.wood),
            1,
          );
          expect(
            deps.pollution.pollution.airPoints,
            0,
          );
          await pumpEventQueue();
          expect(
            messages.single.heroLine,
            "Now it's safe to drink.",
          );
        },
      );

      test(
        'boiling lake water from a plastic bottle gives the plastic back',
        () {
          deps.inventory
            ..add(.cookingPot)
            ..add(.bottleLakeWater);
          addWood(1);

          expect(
            cook(
              .boilBottleLakeWater,
              .wood,
              .campfire,
            ),
            isTrue,
          );
          expect(
            deps.inventory.count(.cleanWater),
            2,
          );
          expect(
            deps.material.count(.plastic),
            1,
          );
        },
      );

      test(
        'boiling water from a SODIS bottle gives the empty bottle back',
        () {
          deps.inventory
            ..add(.cookingPot)
            ..add(.sodisStrainedWater);
          addWood(1);

          expect(
            cook(
              .boilSodisStrainedWater,
              .wood,
              .campfire,
            ),
            isTrue,
          );
          expect(
            deps.inventory.count(.cleanWater),
            2,
          );
          expect(
            deps.inventory.count(.sodisBottle),
            1,
          );
        },
      );

      test(
        'cooks one cattail root into one cooked root',
        () {
          deps.inventory
            ..add(.cookingPot)
            ..add(.cattailRoot)
            ..add(.cattailRoot);
          addWood(1);

          expect(
            cook(
              .cookCattailRoot,
              .wood,
              .campfire,
            ),
            isTrue,
          );
          expect(
            deps.inventory.count(.cattailRoot),
            1,
          );
          expect(
            deps.inventory.count(.cattailRootCooked),
            1,
          );
          expect(
            deps.material.count(.wood),
            0,
          );
        },
      );

      test(
        'turns one wood in the pot plus one wood as fuel into one charcoal',
        () {
          deps.inventory.add(.cookingPot);
          addWood(3);

          expect(
            cook(
              .makeCharcoal,
              .wood,
              .campfire,
            ),
            isTrue,
          );
          expect(
            deps.material.count(.wood),
            1,
          );
          expect(
            deps.material.count(.charcoal),
            1,
          );
        },
      );

      test(
        'burning plastic as fuel pollutes the air',
        () async {
          deps.inventory
            ..add(.cookingPot)
            ..add(.sodisLakeWater);
          deps.material.add(.plastic);

          expect(
            cook(
              .boilSodisLakeWater,
              .plastic,
              .campfire,
            ),
            isTrue,
          );
          expect(
            deps.material.count(.plastic),
            0,
          );
          expect(
            deps.pollution.pollution.airPoints,
            3,
          );
          await pumpEventQueue();
          expect(
            messages.single,
            const FeedbackMessage(
              text: 'You boiled water +2 clean water\nYou burned plastic Air quality −3',
              mood: .sad,
            ),
          );
          expect(
            deps.heroReaction.heard,
            {HeroReaction.plasticBurned},
          );
        },
      );

      test(
        'the third campfire in a day adds smoke',
        () async {
          deps.inventory.add(.cookingPot);
          addWood(6);

          for (var i = 0; i < 3; i++) {
            cook(
              .makeCharcoal,
              .wood,
              .campfire,
            );
          }

          expect(
            deps.pollution.pollution.airPoints,
            1,
          );
          await pumpEventQueue();
          expect(
            messages.last.text,
            'You made charcoal +1 charcoal\nToo many fires today Air quality −1',
          );
          expect(
            deps.heroReaction.heard,
            {HeroReaction.tooManyFires},
          );
        },
      );

      test(
        'the rocket stove gives more and never smokes',
        () {
          deps.inventory
            ..add(.cookingPot)
            ..add(.sodisLakeWater)
            ..add(.cattailRoot);
          deps.material
            ..add(.plastic)
            ..add(.wood)
            ..add(.wood)
            ..add(.wood);

          expect(
            cook(
              .boilSodisLakeWater,
              .plastic,
              .rocketStove,
            ),
            isTrue,
          );
          expect(
            cook(
              .cookCattailRoot,
              .wood,
              .rocketStove,
            ),
            isTrue,
          );
          for (var i = 0; i < 2; i++) {
            deps.inventory.add(.cattailRoot);
            cook(
              .cookCattailRoot,
              .wood,
              .rocketStove,
            );
          }

          expect(
            deps.inventory.count(.cleanWater),
            3,
          );
          expect(
            deps.inventory.count(.cattailRootCooked),
            6,
          );
          expect(
            deps.pollution.pollution.airPoints,
            0,
          );
          expect(
            deps.campfire.uses.countOn(1),
            0,
          );
        },
      );

      test(
        'does nothing when the input is gone',
        () {
          deps.inventory.add(.cookingPot);
          addWood(1);

          expect(
            cook(
              .cookCattailRoot,
              .wood,
              .campfire,
            ),
            isFalse,
          );
          expect(
            deps.material.count(.wood),
            1,
          );
        },
      );

      test(
        'without the fuel the water stays in the fire and comes back when it closes',
        () {
          deps.inventory
            ..add(.cookingPot)
            ..add(.sodisLakeWater);

          expect(
            cook(
              .boilSodisLakeWater,
              .wood,
              .campfire,
            ),
            isFalse,
          );
          expect(
            deps.fire.recipe,
            CampfireRecipe.boilSodisLakeWater,
          );

          ReturnStationItemsUseCase(
            fireRepository: deps.fire,
            inventoryRepository: deps.inventory,
            materialRepository: deps.material,
            workbenchRepository: deps.workbench,
          )();

          expect(
            deps.inventory.count(.sodisLakeWater),
            1,
          );
          expect(
            deps.fire.recipe,
            isNull,
          );
        },
      );
    },
  );

  test(
    'cooks raw mushrooms into cooked mushrooms, two on the rocket stove',
    () async {
      deps.inventory
        ..add(.cookingPot)
        ..add(.mushrooms)
        ..add(.mushrooms);
      addWood(2);

      expect(
        cook(
          .cookMushrooms,
          .wood,
          .campfire,
        ),
        isTrue,
      );
      expect(
        cook(
          .cookMushrooms,
          .wood,
          .rocketStove,
        ),
        isTrue,
      );
      await pumpEventQueue();

      expect(
        deps.inventory.count(.mushroomsCooked),
        3,
      );
      expect(
        deps.inventory.count(.mushrooms),
        0,
      );
      expect(
        messages.first.text,
        'You cooked mushrooms +1 cooked mushrooms',
      );
    },
  );

  test(
    'boils potatoes',
    () async {
      deps.inventory
        ..add(.cookingPot)
        ..add(.potato);
      addWood(1);

      expect(
        cook(
          .boilPotato,
          .wood,
          .campfire,
        ),
        isTrue,
      );
      await pumpEventQueue();

      expect(
        deps.inventory.count(.potatoBoiled),
        1,
      );
      expect(
        messages.single.text,
        'You boiled potatoes +1 boiled potatoes',
      );
    },
  );
}
