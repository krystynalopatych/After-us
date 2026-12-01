import 'package:domain/dialogue/model/hero_reaction.dart';
import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/material/model/game_material.dart';
import 'package:domain/pickup/model/pickup.dart';
import 'package:domain/pickup/model/pickup_kind.dart';
import 'package:domain/pickup/use_case/throw_pickup_use_case.dart';
import 'package:domain/station/model/campfire_fuel.dart';
import 'package:domain/station/model/campfire_recipe.dart';
import 'package:domain/station/model/workbench_item.dart';
import 'package:domain/station/use_case/campfire_recipe_use_case.dart';
import 'package:domain/station/use_case/cook_on_campfire_use_case.dart';
import 'package:domain/station/use_case/craft_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presentation/di/di_container.dart';
import 'package:presentation/feature/game/bloc/game_bloc.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  late TestDependencies deps;
  late List<String> lines;
  late List<FeedbackMessage> messages;

  setUp(() async {
    deps = TestDependencies();
    await deps.register();
    lines = [];
    messages = [];
    final lineSubscription = deps.dialogue.lineStream.listen(lines.add);
    final messageSubscription = deps.feedback.messageStream.listen(messages.add);
    addTearDown(lineSubscription.cancel);
    addTearDown(messageSubscription.cancel);
  });

  Pickup pickup(PickupKind kind) => Pickup(
    id: 0,
    location: .garage,
    kind: kind,
  );

  void addMaterial(
    GameMaterial material,
    int count,
  ) {
    for (var i = 0; i < count; i++) {
      deps.material.add(material);
    }
  }

  group(
    'throwing away',
    () {
      test(
        'oil poured in the forest pollutes the soil once with a message and a hero line',
        () async {
          final throwAway = diContainer.get<ThrowPickupUseCase>();
          throwAway(
            pickup(.oil),
            .forest,
          );
          throwAway(
            pickup(.chlorine),
            .forest,
          );
          await pumpEventQueue();

          expect(
            deps.pollution.pollution.isSoilPolluted,
            isTrue,
          );
          expect(
            messages.map((message) => message.text),
            ['You poured oil in the forest\nThe soil is now polluted'],
          );
          expect(
            lines,
            [HeroReaction.soilPolluted.line],
          );
        },
      );

      test(
        'chlorine poured into the lake pollutes the water',
        () async {
          diContainer.get<ThrowPickupUseCase>()(
            pickup(.chlorine),
            .lake,
          );
          await pumpEventQueue();

          expect(
            deps.pollution.pollution.isWaterPolluted,
            isTrue,
          );
          expect(
            messages.single.text,
            'You poured chlorine into the lake\nThe water is now polluted',
          );
        },
      );

      test(
        'electronics pollute the lake and the soil and add five air points at the garage',
        () {
          final throwAway = diContainer.get<ThrowPickupUseCase>();
          throwAway(
            pickup(.electronics),
            .lake,
          );
          throwAway(
            pickup(.electronics),
            .forest,
          );
          throwAway(
            pickup(.electronics),
            .garage,
          );

          expect(
            deps.pollution.pollution.isWaterPolluted,
            isTrue,
          );
          expect(
            deps.pollution.pollution.isSoilPolluted,
            isTrue,
          );
          expect(
            deps.pollution.pollution.airPoints,
            5,
          );
        },
      );

      test(
        'thrown food still pollutes nothing',
        () {
          diContainer.get<ThrowPickupUseCase>()(
            pickup(.berryBush),
            .lake,
          );

          expect(
            deps.pollution.pollution.isWaterPolluted,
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
        'oil burns as a polluting fuel',
        () async {
          deps.inventory
            ..add(.cookingPot)
            ..add(.cattailRoot);
          addMaterial(
            .oil,
            1,
          );
          deps.fire.load(.cookCattailRoot);

          expect(
            CampfireFuel.fromMaterial(.oil),
            CampfireFuel.oil,
          );
          expect(
            diContainer.get<CookOnCampfireUseCase>()(
              .cookCattailRoot,
              .oil,
              .campfire,
              .level3,
            ),
            isTrue,
          );
          await pumpEventQueue();

          expect(
            deps.pollution.pollution.airPoints,
            3,
          );
          expect(
            deps.material.count(.ash),
            0,
          );
          expect(
            lines,
            [HeroReaction.oilBurned.line],
          );
        },
      );

      test(
        'electronics thrown into the fire add five air points',
        () async {
          deps.inventory.add(.electronics);
          addMaterial(
            .wood,
            1,
          );
          deps.selection.selectSlot(0);

          expect(
            diContainer.get<CampfireRecipeUseCase>()(.campfire),
            CampfireRecipe.burnElectronics,
          );
          expect(
            diContainer.get<CookOnCampfireUseCase>()(
              .burnElectronics,
              .wood,
              .campfire,
              .level3,
            ),
            isTrue,
          );
          await pumpEventQueue();

          expect(
            deps.inventory.count(InventoryItem.electronics),
            0,
          );
          expect(
            deps.pollution.pollution.airPoints,
            5,
          );
          expect(
            messages.last.text,
            'You burned electronics Air quality −5 +1 ash',
          );
          expect(
            lines,
            [HeroReaction.electronicsBurned.line],
          );
        },
      );
    },
  );

  group(
    'workbench',
    () {
      test(
        'chlorine in a bottle of lake water gives three clean water and the bottle back',
        () async {
          deps.workbench
            ..setSlot(
              0,
              const WorkbenchItem.material(.chlorine),
            )
            ..setSlot(
              1,
              const WorkbenchItem.item(.bottleLakeWater),
            );

          expect(
            diContainer.get<CraftUseCase>()(.level3),
            isTrue,
          );
          await pumpEventQueue();

          expect(
            deps.inventory.count(InventoryItem.cleanWater),
            3,
          );
          expect(
            deps.material.count(.plastic),
            1,
          );
          expect(
            lines,
            [HeroReaction.chlorineInWater.line],
          );
        },
      );

      test(
        'taking electronics apart makes the hero react',
        () async {
          deps.workbench.setSlot(
            0,
            const WorkbenchItem.item(.electronics),
          );
          diContainer.get<CraftUseCase>()(.level3);
          await pumpEventQueue();

          expect(
            lines,
            [HeroReaction.electronicsDismantled.line],
          );
        },
      );
    },
  );

  test(
    'the game screen turns grey when the soil is polluted',
    () async {
      final bloc = GameBloc(level: .level3)..add(const GameStarted());
      addTearDown(bloc.close);
      await pumpEventQueue();

      expect(
        bloc.state.isSoilPolluted,
        isFalse,
      );

      deps.pollution.polluteSoil();
      await pumpEventQueue();

      expect(
        bloc.state.isSoilPolluted,
        isTrue,
      );
    },
  );
}
