part of 'mycelium_bloc.dart';

final class MyceliumState extends Equatable {
  final MyceliumPatch patch;

  const MyceliumState({required this.patch});

  MyceliumState copyWith({MyceliumPatch? patch}) => MyceliumState(patch: patch ?? this.patch);

  @override
  List<Object?> get props => [patch];
}
