import 'package:domain/inventory/model/inventory_item.dart';
import 'package:equatable/equatable.dart';

final class Shelter extends Equatable {
  static const ecoBricksNeeded = 3;
  static const myceliumBlocksNeeded = 2;
  static const lampsNeeded = 1;
  static const _roofParts = ecoBricksNeeded + myceliumBlocksNeeded;
  static const partsNeeded = _roofParts + lampsNeeded;

  final int parts;

  const Shelter({required this.parts});

  const Shelter.empty() : parts = 0;

  bool get isStarted => parts > 0;

  bool get hasWalls => parts >= ecoBricksNeeded;

  bool get hasRoof => parts >= _roofParts;

  bool get isBuilt => parts >= partsNeeded;

  InventoryItem? get nextPart => switch (this) {
    Shelter(isBuilt: true) => null,
    Shelter(hasRoof: true) => .moserLamp,
    Shelter(hasWalls: true) => .myceliumBlock,
    _ => .ecoBrick,
  };

  int get layerParts => switch (this) {
    Shelter(hasRoof: true) => parts - _roofParts,
    Shelter(hasWalls: true) => parts - ecoBricksNeeded,
    _ => parts,
  };

  int get layerPartsNeeded => switch (this) {
    Shelter(hasRoof: true) => lampsNeeded,
    Shelter(hasWalls: true) => myceliumBlocksNeeded,
    _ => ecoBricksNeeded,
  };

  Shelter copyWith({int? parts}) => Shelter(parts: parts ?? this.parts);

  @override
  List<Object?> get props => [parts];
}
