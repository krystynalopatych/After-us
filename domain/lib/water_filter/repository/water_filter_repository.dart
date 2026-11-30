abstract interface class WaterFilterRepository {
  int get bottles;

  Stream<int> get bottlesStream;

  void addBottle();

  void restore(int bottles);

  void reset();
}
