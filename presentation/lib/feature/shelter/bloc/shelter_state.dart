part of 'shelter_bloc.dart';

final class ShelterState extends Equatable {
  final List<Shelter> shelters;

  const ShelterState({required this.shelters});

  ShelterState copyWith({List<Shelter>? shelters}) => ShelterState(shelters: shelters ?? this.shelters);

  @override
  List<Object?> get props => [shelters];
}
