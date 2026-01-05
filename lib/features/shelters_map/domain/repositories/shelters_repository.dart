import '../entities/shelter_location.dart';

abstract class SheltersRepository {
  Future<List<ShelterLocation>> getShelters();
}
