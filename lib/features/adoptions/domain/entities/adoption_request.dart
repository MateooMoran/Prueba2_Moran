class AdoptionRequest {
  final String id;
  final String petId;
  final String adopterId;
  final String shelterId;
  final String status; // pending | approved | rejected
  final DateTime createdAt;

  const AdoptionRequest({
    required this.id,
    required this.petId,
    required this.adopterId,
    required this.shelterId,
    required this.status,
    required this.createdAt,
  });
}
