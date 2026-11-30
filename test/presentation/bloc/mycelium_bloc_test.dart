import 'package:domain/mycelium/model/mycelium_block.dart';
import 'package:domain/mycelium/model/mycelium_patch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presentation/feature/mycelium/bloc/mycelium_bloc.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  late TestDependencies deps;

  setUp(() async {
    deps = TestDependencies();
    await deps.register();
  });

  test(
    'shows the growing blocks and a tap collects a ready one',
    () async {
      final bloc = MyceliumBloc()..add(const MyceliumStarted());
      addTearDown(bloc.close);
      await pumpEventQueue();

      deps.mycelium.restore(
        const MyceliumPatch(
          blocks: [
            null,
            MyceliumBlock(seconds: MyceliumBlock.growSeconds),
            null,
            null,
          ],
        ),
      );
      await pumpEventQueue();
      expect(
        bloc.state.patch.readyCount,
        1,
      );

      bloc.add(const MyceliumBlockTapped(1));
      await pumpEventQueue();

      expect(
        bloc.state.patch,
        const MyceliumPatch.empty(),
      );
      expect(
        deps.inventory.count(.myceliumBlock),
        1,
      );
    },
  );
}
