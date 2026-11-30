import 'package:domain/dialogue/model/hero_reaction.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/material/model/game_material.dart';
import 'package:domain/pickup/model/pickup.dart';
import 'package:domain/pickup/model/pickup_kind.dart';
import 'package:domain/pickup/use_case/keep_pickup_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presentation/di/di_container.dart';
import 'package:presentation/feature/level_3/bloc/level_3_bloc.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  late TestDependencies deps;
  late List<String> lines;

  setUp(() async {
    deps = TestDependencies();
    await deps.register();
    lines = [];
    final lineSubscription = deps.dialogue.lineStream.listen(lines.add);
    addTearDown(lineSubscription.cancel);
  });

  Pickup pickup(PickupKind kind) => Pickup(
    id: 0,
    location: .garage,
    kind: kind,
  );

  test(
    'the level 3 bloc plays the intro when it starts but not on retry',
    () async {
      final bloc = Level3Bloc()..add(const Level3Started());
      addTearDown(bloc.close);
      await pumpEventQueue();
      bloc.add(const Level3Retried());
      await pumpEventQueue();

      expect(
        lines,
        [HeroReaction.level3Intro.line],
      );
    },
  );

  test(
    'kept oil and chlorine go to the counter',
    () {
      final keep = diContainer.get<KeepPickupUseCase>();
      keep(pickup(.oil));
      keep(pickup(.chlorine));

      expect(
        deps.material.count(.oil),
        1,
      );
      expect(
        deps.material.count(GameMaterial.chlorine),
        1,
      );
    },
  );

  test(
    'kept electronics take an inventory slot',
    () {
      final isKept = diContainer.get<KeepPickupUseCase>()(pickup(.electronics));

      expect(
        isKept,
        isTrue,
      );
      expect(
        deps.inventory.count(InventoryItem.electronics),
        1,
      );
    },
  );

  test(
    'the first oil, chlorine and electronics pickups each give their hint',
    () async {
      final keep = diContainer.get<KeepPickupUseCase>();
      keep(pickup(.oil));
      keep(pickup(.chlorine));
      keep(pickup(.electronics));
      keep(pickup(.oil));
      await pumpEventQueue();

      expect(
        lines,
        [
          PickupKind.oil.hint,
          PickupKind.chlorine.hint,
          PickupKind.electronics.hint,
        ],
      );
    },
  );
}
