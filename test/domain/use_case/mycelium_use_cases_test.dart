import 'package:domain/book/model/book_record.dart';
import 'package:domain/day/model/game_day.dart';
import 'package:domain/day/use_case/pass_second_use_case.dart';
import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/mycelium/model/mycelium_block.dart';
import 'package:domain/mycelium/model/mycelium_patch.dart';
import 'package:domain/mycelium/use_case/collect_mycelium_block_use_case.dart';
import 'package:domain/progress/use_case/start_level_use_case.dart';
import 'package:domain/save/use_case/save_game_use_case.dart';
import 'package:domain/station/model/workbench_item.dart';
import 'package:domain/station/use_case/craft_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presentation/di/di_container.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  late TestDependencies deps;
  late List<FeedbackMessage> messages;
  late CraftUseCase craft;
  late CollectMyceliumBlockUseCase collect;

  setUp(() async {
    deps = TestDependencies();
    await deps.register();
    craft = diContainer.get();
    collect = diContainer.get();
    messages = [];
    final subscription = deps.feedback.messageStream.listen(messages.add);
    addTearDown(subscription.cancel);
  });

  void putCardboardAndMushroom() {
    deps.workbench
      ..setSlot(
        0,
        const WorkbenchItem.material(.cardboard),
      )
      ..setSlot(
        1,
        const WorkbenchItem.item(.mushrooms),
      );
  }

  void grow(int seconds) {
    final passSecond = diContainer.get<PassSecondUseCase>();
    for (var i = 0; i < seconds; i++) {
      passSecond(.level3);
    }
  }

  group(
    'crafting a mycelium block',
    () {
      test(
        'cardboard and a mushroom start a block growing on level 3 and write the book record',
        () async {
          putCardboardAndMushroom();

          expect(
            craft(.level3),
            isTrue,
          );
          expect(
            deps.mycelium.patch.blocks,
            const [MyceliumBlock.planted(), null, null, null],
          );
          expect(
            deps.workbench.slots.nonNulls,
            isEmpty,
          );
          expect(
            deps.inventory.count(.myceliumBlock),
            0,
          );
          expect(
            deps.book.book.records,
            contains(BookRecord.myceliumBlock),
          );
          await pumpEventQueue();
          expect(
            messages.single.text,
            'A mycelium block started to grow near the house',
          );
        },
      );

      test(
        'does not work before level 3',
        () async {
          putCardboardAndMushroom();

          expect(
            craft(.level2),
            isFalse,
          );
          expect(
            deps.mycelium.patch,
            const MyceliumPatch.empty(),
          );
          await pumpEventQueue();
          expect(
            messages.single.text,
            'Nothing can be crafted from this',
          );
        },
      );

      test(
        'keeps the items on the bench when all four spots are taken',
        () async {
          for (var i = 0; i < MyceliumPatch.spotCount; i++) {
            putCardboardAndMushroom();
            craft(.level3);
          }
          putCardboardAndMushroom();
          messages.clear();

          expect(
            craft(.level3),
            isFalse,
          );
          expect(
            deps.workbench.slots.nonNulls,
            hasLength(2),
          );
          await pumpEventQueue();
          expect(
            messages.last.text,
            'All mycelium spots are taken',
          );
        },
      );
    },
  );

  group(
    'growing and collecting',
    () {
      test(
        'a block is ready after two days, says so once and goes to the inventory',
        () async {
          putCardboardAndMushroom();
          craft(.level3);
          deps.mycelium.restore(
            const MyceliumPatch(
              blocks: [
                MyceliumBlock(seconds: MyceliumBlock.growSeconds - 1),
                null,
                null,
                null,
              ],
            ),
          );
          await pumpEventQueue();
          messages.clear();

          collect(0);
          await pumpEventQueue();
          expect(
            messages.single.text,
            'The mycelium block is not ready yet',
          );

          grow(1);
          await pumpEventQueue();
          expect(
            deps.mycelium.patch.blocks.first?.isReady,
            isTrue,
          );
          expect(
            messages.where((message) => message.text == 'A mycelium block is ready'),
            hasLength(1),
          );

          collect(0);
          expect(
            deps.inventory.count(.myceliumBlock),
            1,
          );
          expect(
            deps.mycelium.patch,
            const MyceliumPatch.empty(),
          );
        },
      );

      test(
        'a full inventory keeps the ready block in its spot',
        () async {
          deps.mycelium.restore(
            const MyceliumPatch(
              blocks: [
                MyceliumBlock(seconds: MyceliumBlock.growSeconds),
                null,
                null,
                null,
              ],
            ),
          );
          for (var i = 0; i < 60; i++) {
            deps.inventory.add(.berries);
          }

          collect(0);
          await pumpEventQueue();

          expect(
            deps.mycelium.patch.blocks.first?.isReady,
            isTrue,
          );
          expect(
            deps.inventory.count(InventoryItem.myceliumBlock),
            0,
          );
          expect(
            messages.single.text,
            'Your inventory is full',
          );
        },
      );

      test(
        'a tap on an empty spot does nothing',
        () async {
          collect(2);
          await pumpEventQueue();

          expect(
            messages,
            isEmpty,
          );
        },
      );
    },
  );

  test(
    'a save keeps the growing blocks and a new level start clears them',
    () {
      final startLevel = diContainer.get<StartLevelUseCase>();
      startLevel(.level3);
      putCardboardAndMushroom();
      craft(.level3);
      grow(GameDay.secondsPerDay ~/ 2);
      final saved = deps.mycelium.patch;

      diContainer.get<SaveGameUseCase>()(.level3);
      startLevel(.level3);
      expect(
        deps.mycelium.patch,
        const MyceliumPatch.empty(),
      );

      deps.save.load(deps.save.saves.single);
      startLevel(.level3);
      expect(
        deps.mycelium.patch,
        saved,
      );
    },
  );
}
