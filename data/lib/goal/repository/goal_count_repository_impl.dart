import 'dart:async';

import 'package:domain/goal/model/counted_goal.dart';
import 'package:domain/goal/repository/goal_count_repository.dart';

final class GoalCountRepositoryImpl implements GoalCountRepository {
  final _countsController = StreamController<Map<CountedGoal, int>>.broadcast();
  Map<CountedGoal, int> _counts = const {};

  @override
  Map<CountedGoal, int> get counts => _counts;

  @override
  Stream<Map<CountedGoal, int>> get countsStream => _countsController.stream;

  @override
  void add(CountedGoal goal) => _update({
    ..._counts,
    goal: (_counts[goal] ?? 0) + 1,
  });

  @override
  void restore(Map<CountedGoal, int> counts) => _update(counts);

  @override
  void reset() => _update(const {});

  void _update(Map<CountedGoal, int> counts) {
    _counts = Map.unmodifiable(counts);
    _countsController.add(_counts);
  }
}
