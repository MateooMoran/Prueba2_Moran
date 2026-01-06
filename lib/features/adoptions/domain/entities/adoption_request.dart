class AdoptionRequest {
  final String id;
  final String petId;
  final String adopterId;
  final String shelterId;
  final String status; // pending | approved | rejected
  final DateTime createdAt;

  // Datos extra opcionales para la UI (no cambian el esquema SQL)
  final String? petName;
  final String? petImageUrl;
  final String? shelterName;
  final String? adopterName;

  const AdoptionRequest({
    required this.id,
    required this.petId,
    required this.adopterId,
    required this.shelterId,
    required this.status,
    required this.createdAt,
    this.petName,
    this.petImageUrl,
    this.shelterName,
    this.adopterName,
  });
}
