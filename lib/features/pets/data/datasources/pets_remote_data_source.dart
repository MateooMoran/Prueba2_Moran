import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/pet.dart';
import '../models/pet_model.dart';

class PetsRemoteDataSource {
  final SupabaseClient client;

  PetsRemoteDataSource(this.client);

  Future<List<Pet>> getAvailablePets() async {
    final response = await client
        .from('pets')
        .select()
        .eq('status', 'available')
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => PetModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Pet>> getShelterPets(String shelterId) async {
    final response = await client
        .from('pets')
        .select()
        .eq('shelter_id', shelterId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => PetModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<Pet> createPet(Pet pet) async {
    final model = PetModel(
      id: pet.id,
      shelterId: pet.shelterId,
      name: pet.name,
      species: pet.species,
      breed: pet.breed,
      age: pet.age,
      description: pet.description,
      imageUrl: pet.imageUrl,
      status: pet.status,
    );

    final response = await client.from('pets').insert(model.toMap()).select().single();
    return PetModel.fromMap(response as Map<String, dynamic>);
  }

  Future<Pet> updatePet(Pet pet) async {
    final model = PetModel(
      id: pet.id,
      shelterId: pet.shelterId,
      name: pet.name,
      species: pet.species,
      breed: pet.breed,
      age: pet.age,
      description: pet.description,
      imageUrl: pet.imageUrl,
      status: pet.status,
    );

    final response = await client
        .from('pets')
        .update(model.toMap())
        .eq('id', pet.id)
        .select()
        .single();
    return PetModel.fromMap(response as Map<String, dynamic>);
  }

  Future<void> deletePet(String petId) async {
    await client.from('pets').delete().eq('id', petId);
  }

  Future<String?> uploadPetImage(XFile file) async {
    final fileBytes = await file.readAsBytes();
    final path = 'pets/${DateTime.now().millisecondsSinceEpoch}_${file.name}';

    await client.storage.from('pets_images').uploadBinary(path, fileBytes);

    final publicUrl = client.storage.from('pets_images').getPublicUrl(path);
    return publicUrl;
  }
}
