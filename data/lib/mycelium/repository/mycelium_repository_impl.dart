import 'dart:async';

import 'package:domain/mycelium/model/mycelium_block.dart';
import 'package:domain/mycelium/model/mycelium_patch.dart';
import 'package:domain/mycelium/repository/mycelium_repository.dart';

final class MyceliumRepositoryImpl implements MyceliumRepository {
  final _patchController = StreamController<MyceliumPatch>.broadcast();
  MyceliumPatch _patch = const .empty();

  @override
  MyceliumPatch get patch => _patch;

  @override
  Stream<MyceliumPatch> get patchStream => _patchController.stream;

  @override
  bool plant() {
    final spot = _patch.freeSpot;
    if (spot == null) {
      return false;
    }
    _setBlock(
      spot,
      const .planted(),
    );
    return true;
  }

  @override
  void tick() {
    if (!_patch.blocks.any((block) => block != null && !block.isReady)) {
      return;
    }
    _update(
      _patch.copyWith(
        blocks: [
          for (final block in _patch.blocks)
            if (block == null || block.isReady) block else block.copyWith(seconds: block.seconds + 1),
        ],
      ),
    );
  }

  @override
  void collect(int spot) => _setBlock(
    spot,
    null,
  );

  @override
  void restore(MyceliumPatch patch) => _update(patch);

  @override
  void reset() => _update(const .empty());

  void _setBlock(
    int spot,
    MyceliumBlock? block,
  ) => _update(
    _patch.copyWith(
      blocks: [
        for (final (index, current) in _patch.blocks.indexed) index == spot ? block : current,
      ],
    ),
  );

  void _update(MyceliumPatch patch) {
    _patch = patch.copyWith(blocks: List.unmodifiable(patch.blocks));
    _patchController.add(_patch);
  }
}
