import 'package:data/mycelium/repository/mycelium_repository_impl.dart';
import 'package:domain/mycelium/model/mycelium_block.dart';
import 'package:domain/mycelium/model/mycelium_patch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'plants into free spots, grows each block until ready and frees a collected spot',
    () {
      final repository = MyceliumRepositoryImpl()..tick();
      expect(
        repository.patch,
        const MyceliumPatch.empty(),
      );

      for (var i = 0; i < MyceliumPatch.spotCount; i++) {
        expect(
          repository.plant(),
          isTrue,
        );
      }
      expect(
        repository.plant(),
        isFalse,
      );

      for (var i = 0; i < MyceliumBlock.growSeconds + 5; i++) {
        repository.tick();
      }
      expect(
        repository.patch.readyCount,
        MyceliumPatch.spotCount,
      );
      expect(
        repository.patch.blocks.first,
        const MyceliumBlock(seconds: MyceliumBlock.growSeconds),
      );

      repository.collect(1);
      expect(
        repository.patch.freeSpot,
        1,
      );
      repository.plant();
      expect(
        repository.patch.blocks[1],
        const MyceliumBlock.planted(),
      );

      repository.reset();
      expect(
        repository.patch,
        const MyceliumPatch.empty(),
      );
    },
  );

  test(
    'pushes every change to the stream',
    () async {
      final repository = MyceliumRepositoryImpl();
      final patches = <MyceliumPatch>[];
      final subscription = repository.patchStream.listen(patches.add);
      addTearDown(subscription.cancel);

      repository
        ..plant()
        ..tick();
      await pumpEventQueue();

      expect(
        patches.map((patch) => patch.blocks.first),
        const [MyceliumBlock.planted(), MyceliumBlock(seconds: 1)],
      );
    },
  );
}
