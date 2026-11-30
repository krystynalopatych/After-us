import 'package:domain/construction/model/construction.dart';
import 'package:domain/construction/repository/construction_repository.dart';
import 'package:domain/goal/model/counted_goal.dart';
import 'package:domain/goal/repository/goal_count_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:presentation/di/di_container.dart';

part 'goal_event.dart';
part 'goal_state.dart';

class GoalBloc extends Bloc<GoalEvent, GoalState> {
  final ConstructionRepository _constructionRepository;
  final GoalCountRepository _goalCountRepository;

  GoalBloc()
    : _constructionRepository = diContainer.get(),
      _goalCountRepository = diContainer.get(),
      super(
        GoalState(
          built: diContainer.get<ConstructionRepository>().built,
          counts: diContainer.get<GoalCountRepository>().counts,
        ),
      ) {
    on<GoalStarted>(_onStarted);
  }

  Future<void> _onStarted(
    GoalStarted event,
    Emitter<GoalState> emit,
  ) {
    emit(
      state.copyWith(
        built: _constructionRepository.built,
        counts: _goalCountRepository.counts,
      ),
    );
    return Future.wait([
      emit.forEach(
        _constructionRepository.builtStream,
        onData: (built) => state.copyWith(built: built),
      ),
      emit.forEach(
        _goalCountRepository.countsStream,
        onData: (counts) => state.copyWith(counts: counts),
      ),
    ]);
  }
}
