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

    // En creación dejamos que la base de datos genere el UUID de `id`
    final insertData = model.toMap()
      ..remove('id');

    final response = await client
        .from('pets')
        .insert(insertData)
        .select()
        .single();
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

  /// Guarda hasta 3 URLs de imágenes para una mascota.
  /// Borra primero las anteriores si [imageUrls] no está vacío.
  Future<void> savePetImages(String petId, List<String> imageUrls) async {
    // Limitar siempre a máximo 3 por seguridad
    final limited = imageUrls.take(3).toList();

    if (limited.isEmpty) {
      return;
    }

    // Borrar imágenes anteriores de esta mascota
    await client.from('pet_images').delete().eq('pet_id', petId);

    // Insertar las nuevas
    final rows = limited
        .map((url) => {
              'pet_id': petId,
              'image_url': url,
            })
        .toList();

    await client.from('pet_images').insert(rows);
  }

  /// Obtiene todas las imágenes asociadas a una mascota (máximo 3 por la app).
  Future<List<String>> getPetImages(String petId) async {
    final response = await client
        .from('pet_images')
        .select('image_url')
        .eq('pet_id', petId)
        .order('created_at', ascending: true);

    return (response as List<dynamic>)
        .map((e) => (e as Map<String, dynamic>)['image_url'] as String)
        .toList();
  }
}
