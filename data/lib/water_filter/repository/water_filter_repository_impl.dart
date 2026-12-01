import 'dart:async';

import 'package:domain/water_filter/repository/water_filter_repository.dart';

final class WaterFilterRepositoryImpl implements WaterFilterRepository {
  final _bottlesController = StreamController<int>.broadcast();
  int _bottles = 0;

  @override
  int get bottles => _bottles;

  @override
  Stream<int> get bottlesStream => _bottlesController.stream;

  @override
  void addBottle() => _update(_bottles + 1);

  @override
  void restore(int bottles) => _update(bottles);

  @override
  void reset() => _update(0);

  void _update(int bottles) {
    _bottles = bottles;
    _bottlesController.add(bottles);
  }
}
