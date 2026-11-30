import 'package:data/shelter/repository/shelter_repository_impl.dart';
import 'package:domain/shelter/model/shelter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'adds parts to one site, stops at a built shelter and resets both sites',
    () async {
      final repository = ShelterRepositoryImpl();
      final changes = <List<Shelter>>[];
      final subscription = repository.sheltersStream.listen(changes.add);
      addTearDown(subscription.cancel);

      for (var i = 0; i < Shelter.partsNeeded + 2; i++) {
        repository.addPart(1);
      }
      expect(
        repository.shelters,
        const [Shelter.empty(), Shelter(parts: Shelter.partsNeeded)],
      );

      repository.reset();
      await pumpEventQueue();
      expect(
        repository.shelters,
        const [Shelter.empty(), Shelter.empty()],
      );
      expect(
        changes,
        hasLength(Shelter.partsNeeded + 3),
      );
    },
  );
}
