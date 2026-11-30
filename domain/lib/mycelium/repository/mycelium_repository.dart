import 'package:domain/mycelium/model/mycelium_patch.dart';

abstract interface class MyceliumRepository {
  MyceliumPatch get patch;

  Stream<MyceliumPatch> get patchStream;

  bool plant();

  void tick();

  void collect(int spot);

  void restore(MyceliumPatch patch);

  void reset();
}
