import 'package:domain/mycelium/model/mycelium_block.dart';
import 'package:equatable/equatable.dart';

final class MyceliumPatch extends Equatable {
  static const spotCount = 4;

  final List<MyceliumBlock?> blocks;

  const MyceliumPatch({required this.blocks});

  const MyceliumPatch.empty() : blocks = const [null, null, null, null];

  int? get freeSpot {
    final spot = blocks.indexOf(null);
    return spot < 0 ? null : spot;
  }

  int get readyCount => blocks.nonNulls.where((block) => block.isReady).length;

  MyceliumPatch copyWith({List<MyceliumBlock?>? blocks}) => MyceliumPatch(blocks: blocks ?? this.blocks);

  @override
  List<Object?> get props => [blocks];
}
