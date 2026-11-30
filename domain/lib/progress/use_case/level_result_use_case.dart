import 'package:domain/construction/repository/construction_repository.dart';
import 'package:domain/day/repository/day_repository.dart';
import 'package:domain/goal/repository/goal_count_repository.dart';
import 'package:domain/progress/model/game_level.dart';
import 'package:domain/progress/model/level_result.dart';

final class LevelResultUseCase {
  final ConstructionRepository _constructionRepository;
  final DayRepository _dayRepository;
  final GoalCountRepository _goalCountRepository;

  const LevelResultUseCase({
    required this._constructionRepository,
    required this._dayRepository,
    required this._goalCountRepository,
  });

  LevelResult? result(GameLevel level) {
    final outcome = _dayRepository.outcome;
    if (outcome == null) {
      return null;
    }
    final built = _constructionRepository.built;
    return LevelResult(
      outcome: outcome,
      missingGoals: [
        for (final goal in level.goals)
          if (!built.contains(goal)) goal,
      ],
      missingCountedGoals: level.missingCountedGoals(_goalCountRepository.counts),
    );
  }

  Stream<LevelResult?> resultStream(GameLevel level) => _dayRepository.outcomeStream.map((_) => result(level));
}
