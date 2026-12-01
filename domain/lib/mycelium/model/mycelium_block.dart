import 'package:domain/day/model/game_day.dart';
import 'package:equatable/equatable.dart';

final class MyceliumBlock extends Equatable {
  static const growSeconds = GameDay.secondsPerDay * 2;

  final int seconds;

  const MyceliumBlock({required this.seconds});

  const MyceliumBlock.planted() : seconds = 0;

  bool get isReady => seconds >= growSeconds;

  double get progress => seconds / growSeconds;

  MyceliumBlock copyWith({int? seconds}) => MyceliumBlock(seconds: seconds ?? this.seconds);

  @override
  List<Object?> get props => [seconds];
}
