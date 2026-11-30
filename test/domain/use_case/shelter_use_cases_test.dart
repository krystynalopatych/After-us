import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/progress/use_case/start_level_use_case.dart';
import 'package:domain/save/use_case/save_game_use_case.dart';
import 'package:domain/shelter/model/shelter.dart';
import 'package:domain/shelter/use_case/build_shelter_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presentation/di/di_container.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  late TestDependencies deps;
  late List<FeedbackMessage> messages;
  late BuildShelterUseCase build;

  setUp(() async {
    deps = TestDependencies();
    await deps.register();
    build = diContainer.get();
    messages = [];
    final subscription = deps.feedback.messageStream.listen(messages.add);
    addTearDown(subscription.cancel);
  });

  void select(
    InventoryItem item, [
    int count = 1,
  ]) {
    for (var i = 0; i < count; i++) {
      deps.inventory.add(item);
    }
    deps.selection.selectSlot(deps.inventory.stacks.indexWhere((stack) => stack.item == item));
  }

  void buildWith(
    InventoryItem item,
    int count, {
    int site = 0,
  }) {
    select(
      item,
      count,
    );
    for (var i = 0; i < count; i++) {
      build(site);
    }
  }

  group(
    'Shelter',
    () {
      test(
        'goes eco-bricks, then mycelium blocks, then a Moser lamp',
        () {
          const steps = [
            (Shelter.empty(), InventoryItem.ecoBrick, 0, 3),
            (Shelter(parts: 2), InventoryItem.ecoBrick, 2, 3),
            (Shelter(parts: 3), InventoryItem.myceliumBlock, 0, 2),
            (Shelter(parts: 4), InventoryItem.myceliumBlock, 1, 2),
            (Shelter(parts: 5), InventoryItem.moserLamp, 0, 1),
          ];
          for (final (shelter, part, layerParts, layerPartsNeeded) in steps) {
            expect(
              shelter.nextPart,
              part,
            );
            expect(
              shelter.layerParts,
              layerParts,
            );
            expect(
              shelter.layerPartsNeeded,
              layerPartsNeeded,
            );
          }
          expect(
            const Shelter(parts: Shelter.partsNeeded).nextPart,
            isNull,
          );
        },
      );
    },
  );

  group(
    'building',
    () {
      test(
        'three eco-bricks raise the walls, two mycelium blocks the roof and a lamp finishes it',
        () async {
          buildWith(
            .ecoBrick,
            3,
          );
          expect(
            deps.shelter.shelters.first.hasWalls,
            isTrue,
          );
          expect(
            deps.inventory.count(.ecoBrick),
            0,
          );
          expect(
            deps.selection.selection.slot,
            isNull,
          );

          buildWith(
            .myceliumBlock,
            2,
          );
          expect(
            deps.shelter.shelters.first.hasRoof,
            isTrue,
          );

          buildWith(
            .moserLamp,
            1,
          );
          expect(
            deps.shelter.shelters.first.isBuilt,
            isTrue,
          );
          expect(
            deps.shelter.shelters.last,
            const Shelter.empty(),
          );
          await pumpEventQueue();
          expect(
            messages.map((message) => message.text),
            [
              'You put an eco-brick 1/3',
              'You put an eco-brick 2/3',
              'The eco-brick walls are up Now a mycelium roof',
              'You put a mycelium block 1/2',
              'The shelter is built Now hang a Moser lamp',
              'The Moser lamp lights up the shelter',
            ],
          );
        },
      );

      test(
        'the wrong item or none says what the site needs now and takes nothing',
        () async {
          build(0);
          select(.myceliumBlock);
          build(0);
          buildWith(
            .ecoBrick,
            1,
          );
          await pumpEventQueue();
          messages.clear();
          deps.selection.selectMaterial(.wood);
          build(0);
          await pumpEventQueue();

          expect(
            deps.inventory.count(.myceliumBlock),
            1,
          );
          expect(
            deps.shelter.shelters.first,
            const Shelter(parts: 1),
          );
          expect(
            messages.single.text,
            'Put an eco-brick here (1/3)',
          );
        },
      );

      test(
        'asks for a lamp once the roof is on and says a finished shelter is ready',
        () async {
          deps.shelter.restore(const [Shelter(parts: 5), Shelter(parts: Shelter.partsNeeded)]);

          build(0);
          build(1);
          await pumpEventQueue();

          expect(
            messages.map((message) => message.text),
            ['Put a Moser lamp here', 'This shelter is ready'],
          );
        },
      );

      test(
        'both sites can be built at the same time',
        () {
          buildWith(
            .ecoBrick,
            2,
          );
          buildWith(
            .ecoBrick,
            1,
            site: 1,
          );

          expect(
            deps.shelter.shelters,
            const [Shelter(parts: 2), Shelter(parts: 1)],
          );
        },
      );
    },
  );

  test(
    'a save keeps the shelters and a new level start clears them',
    () {
      final startLevel = diContainer.get<StartLevelUseCase>();
      startLevel(.level3);
      buildWith(
        .ecoBrick,
        2,
      );

      diContainer.get<SaveGameUseCase>()(.level3);
      startLevel(.level3);
      expect(
        deps.shelter.shelters,
        const [Shelter.empty(), Shelter.empty()],
      );

      deps.save.load(deps.save.saves.single);
      startLevel(.level3);
      expect(
        deps.shelter.shelters.first,
        const Shelter(parts: 2),
      );
    },
  );
}
