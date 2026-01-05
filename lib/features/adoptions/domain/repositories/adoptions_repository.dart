import '../entities/adoption_request.dart';

abstract class AdoptionsRepository {
  Future<AdoptionRequest> createRequest({
    required String petId,
    required String adopterId,
    required String shelterId,
  });

  Future<List<AdoptionRequest>> getRequestsForAdopter(String adopterId);
  Future<List<AdoptionRequest>> getRequestsForShelter(String shelterId);

  Future<AdoptionRequest> updateStatus({
    required String requestId,
    required String status,
  });

  Stream<AdoptionRequest> watchRequest(String requestId);
}
