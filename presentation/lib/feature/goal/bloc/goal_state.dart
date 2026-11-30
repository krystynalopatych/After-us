part of 'goal_bloc.dart';

final class GoalState extends Equatable {
  final Set<Construction> built;
  final Map<CountedGoal, int> counts;

  const GoalState({
    required this.built,
    this.counts = const {},
  });

  GoalState copyWith({
    Set<Construction>? built,
    Map<CountedGoal, int>? counts,
  }) => GoalState(
    built: built ?? this.built,
    counts: counts ?? this.counts,
  );

  @override
  List<Object?> get props => [built, counts];
}
