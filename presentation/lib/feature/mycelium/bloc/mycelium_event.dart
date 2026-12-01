part of 'mycelium_bloc.dart';

sealed class MyceliumEvent extends Equatable {
  const MyceliumEvent();

  @override
  List<Object?> get props => [];
}

final class MyceliumStarted extends MyceliumEvent {
  const MyceliumStarted();
}

final class MyceliumBlockTapped extends MyceliumEvent {
  final int spot;

  const MyceliumBlockTapped(this.spot);

  @override
  List<Object?> get props => [spot];
}
