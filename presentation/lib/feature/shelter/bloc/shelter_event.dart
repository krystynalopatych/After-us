part of 'shelter_bloc.dart';

sealed class ShelterEvent extends Equatable {
  const ShelterEvent();

  @override
  List<Object?> get props => [];
}

final class ShelterStarted extends ShelterEvent {
  const ShelterStarted();
}

final class ShelterSiteTapped extends ShelterEvent {
  final int site;

  const ShelterSiteTapped(this.site);

  @override
  List<Object?> get props => [site];
}
