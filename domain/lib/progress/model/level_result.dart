import 'package:domain/construction/model/construction.dart';
import 'package:domain/day/model/level_outcome.dart';
import 'package:domain/goal/model/counted_goal.dart';
import 'package:equatable/equatable.dart';

final class LevelResult extends Equatable {
  final LevelOutcome outcome;
  final List<Construction> missingGoals;
  final List<CountedGoal> missingCountedGoals;

  const LevelResult({
    required this.outcome,
    this.missingGoals = const [],
    this.missingCountedGoals = const [],
  });

  LevelResult copyWith({
    LevelOutcome? outcome,
    List<Construction>? missingGoals,
    List<CountedGoal>? missingCountedGoals,
  }) => LevelResult(
    outcome: outcome ?? this.outcome,
    missingGoals: missingGoals ?? this.missingGoals,
    missingCountedGoals: missingCountedGoals ?? this.missingCountedGoals,
  );

  @override
  List<Object?> get props => [
    outcome,
    missingGoals,
    missingCountedGoals,
  ];
}
