import '../../domain/entities/pet.dart';

class PetModel extends Pet {
  const PetModel({
    required super.id,
    required super.shelterId,
    required super.name,
    required super.species,
    super.breed,
    super.age,
    super.description,
    super.imageUrl,
    super.status,
  });

  factory PetModel.fromMap(Map<String, dynamic> map) {
    return PetModel(
      id: map['id'] as String,
      shelterId: map['shelter_id'] as String,
      name: map['name'] as String,
      species: map['species'] as String,
      breed: map['breed'] as String?,
      age: map['age'] as int?,
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String?,
      status: map['status'] as String? ?? 'available',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'shelter_id': shelterId,
      'name': name,
      'species': species,
      'breed': breed,
      'age': age,
      'description': description,
      'image_url': imageUrl,
      'status': status,
    };
  }
}
