import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/pet.dart';
import '../../domain/repositories/pets_repository.dart';
import '../datasources/pets_remote_data_source.dart';

class PetsRepositoryImpl implements PetsRepository {
  PetsRepositoryImpl() : _dataSource = PetsRemoteDataSource(Supabase.instance.client);

  final PetsRemoteDataSource _dataSource;

  @override
  Future<List<Pet>> getAvailablePets() {
    return _dataSource.getAvailablePets();
  }

  @override
  Future<List<Pet>> getShelterPets(String shelterId) {
    return _dataSource.getShelterPets(shelterId);
  }

  @override
  Future<Pet> createPet(Pet pet) {
    return _dataSource.createPet(pet);
  }

  @override
  Future<Pet> updatePet(Pet pet) {
    return _dataSource.updatePet(pet);
  }

  @override
  Future<void> deletePet(String petId) {
    return _dataSource.deletePet(petId);
  }
}
