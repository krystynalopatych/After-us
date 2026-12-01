import 'package:domain/goal/model/counted_goal.dart';

abstract interface class GoalCountRepository {
  Map<CountedGoal, int> get counts;

  Stream<Map<CountedGoal, int>> get countsStream;

  void add(CountedGoal goal);

  void restore(Map<CountedGoal, int> counts);

  void reset();
}
