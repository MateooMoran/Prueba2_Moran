import '../entities/pet.dart';

abstract class PetsRepository {
  Future<List<Pet>> getAvailablePets();
  Future<List<Pet>> getShelterPets(String shelterId);
  Future<Pet> createPet(Pet pet);
  Future<Pet> updatePet(Pet pet);
  Future<void> deletePet(String petId);
}
