import 'package:domain/shelter/model/shelter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presentation/feature/shelter/bloc/shelter_bloc.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  late TestDependencies deps;

  setUp(() async {
    deps = TestDependencies();
    await deps.register();
  });

  test(
    'shows the shelters and a tap with an eco-brick builds',
    () async {
      final bloc = ShelterBloc()..add(const ShelterStarted());
      addTearDown(bloc.close);
      await pumpEventQueue();
      deps.inventory.add(.ecoBrick);
      deps.selection.selectSlot(0);

      bloc.add(const ShelterSiteTapped(1));
      await pumpEventQueue();

      expect(
        bloc.state.shelters,
        const [Shelter.empty(), Shelter(parts: 1)],
      );
    },
  );
}
