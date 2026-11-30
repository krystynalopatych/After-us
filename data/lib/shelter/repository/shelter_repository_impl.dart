import 'dart:async';

import 'package:domain/shelter/model/shelter.dart';
import 'package:domain/shelter/repository/shelter_repository.dart';

final class ShelterRepositoryImpl implements ShelterRepository {
  static const _empty = [Shelter.empty(), Shelter.empty()];

  final _sheltersController = StreamController<List<Shelter>>.broadcast();
  List<Shelter> _shelters = _empty;

  @override
  List<Shelter> get shelters => List.unmodifiable(_shelters);

  @override
  Stream<List<Shelter>> get sheltersStream => _sheltersController.stream;

  @override
  void addPart(int site) => _update([
    for (final (index, shelter) in _shelters.indexed)
      index == site && !shelter.isBuilt ? shelter.copyWith(parts: shelter.parts + 1) : shelter,
  ]);

  @override
  void restore(List<Shelter> shelters) => _update(shelters);

  @override
  void reset() => _update(_empty);

  void _update(List<Shelter> shelters) {
    _shelters = List.unmodifiable(shelters);
    _sheltersController.add(_shelters);
  }
}
