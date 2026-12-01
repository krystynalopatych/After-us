import 'package:domain/mycelium/model/mycelium_patch.dart';
import 'package:domain/mycelium/repository/mycelium_repository.dart';
import 'package:domain/mycelium/use_case/collect_mycelium_block_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:presentation/di/di_container.dart';

part 'mycelium_event.dart';
part 'mycelium_state.dart';

class MyceliumBloc extends Bloc<MyceliumEvent, MyceliumState> {
  final CollectMyceliumBlockUseCase _collectMyceliumBlockUseCase;
  final MyceliumRepository _myceliumRepository;

  MyceliumBloc()
    : _collectMyceliumBlockUseCase = diContainer.get(),
      _myceliumRepository = diContainer.get(),
      super(MyceliumState(patch: diContainer.get<MyceliumRepository>().patch)) {
    on<MyceliumStarted>(_onStarted);
    on<MyceliumBlockTapped>((event, emit) => _collectMyceliumBlockUseCase(event.spot));
  }

  Future<void> _onStarted(
    MyceliumStarted event,
    Emitter<MyceliumState> emit,
  ) {
    emit(state.copyWith(patch: _myceliumRepository.patch));
    return emit.forEach(
      _myceliumRepository.patchStream,
      onData: (patch) => state.copyWith(patch: patch),
    );
  }
}
