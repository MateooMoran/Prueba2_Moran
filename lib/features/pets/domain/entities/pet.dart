class Pet {
  final String id;
  final String shelterId;
  final String name;
  final String species;
  final String? breed;
  final int? age;
  final String? description;
  final String? imageUrl;
  final String status; // available | adopted | hidden

  const Pet({
    required this.id,
    required this.shelterId,
    required this.name,
    required this.species,
    this.breed,
    this.age,
    this.description,
    this.imageUrl,
    this.status = 'available',
  });
}
