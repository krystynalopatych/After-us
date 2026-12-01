import 'package:domain/shelter/model/shelter.dart';

abstract interface class ShelterRepository {
  List<Shelter> get shelters;

  Stream<List<Shelter>> get sheltersStream;

  void addPart(int site);

  void restore(List<Shelter> shelters);

  void reset();
}
