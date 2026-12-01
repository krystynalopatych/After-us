import 'package:domain/shelter/model/shelter.dart';
import 'package:domain/shelter/repository/shelter_repository.dart';
import 'package:domain/shelter/use_case/build_shelter_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:presentation/di/di_container.dart';

part 'shelter_event.dart';
part 'shelter_state.dart';

class ShelterBloc extends Bloc<ShelterEvent, ShelterState> {
  final BuildShelterUseCase _buildShelterUseCase;
  final ShelterRepository _shelterRepository;

  ShelterBloc()
    : _buildShelterUseCase = diContainer.get(),
      _shelterRepository = diContainer.get(),
      super(ShelterState(shelters: diContainer.get<ShelterRepository>().shelters)) {
    on<ShelterStarted>(_onStarted);
    on<ShelterSiteTapped>((event, emit) => _buildShelterUseCase(event.site));
  }

  Future<void> _onStarted(
    ShelterStarted event,
    Emitter<ShelterState> emit,
  ) {
    emit(state.copyWith(shelters: _shelterRepository.shelters));
    return emit.forEach(
      _shelterRepository.sheltersStream,
      onData: (shelters) => state.copyWith(shelters: shelters),
    );
  }
}
