import 'package:data/pickup/repository/pickup_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presentation/feature/level_3/model/level_3_config.dart';

void main() {
  test(
    'every level 3 pickup has a screen spot',
    () {
      final pickups = (PickupRepositoryImpl()..startLevel(.level3)).pickups;

      expect(
        Level3Config.pickupSpots,
        hasLength(pickups.length),
      );
    },
  );
}
