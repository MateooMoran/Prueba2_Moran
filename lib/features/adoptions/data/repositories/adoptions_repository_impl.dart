import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/adoption_request.dart';
import '../../domain/repositories/adoptions_repository.dart';
import '../datasources/adoptions_remote_data_source.dart';

class AdoptionsRepositoryImpl implements AdoptionsRepository {
  AdoptionsRepositoryImpl()
      : _dataSource = AdoptionsRemoteDataSource(Supabase.instance.client);

  final AdoptionsRemoteDataSource _dataSource;

  @override
  Future<AdoptionRequest> createRequest({
    required String petId,
    required String adopterId,
    required String shelterId,
  }) {
    return _dataSource.createRequest(
      petId: petId,
      adopterId: adopterId,
      shelterId: shelterId,
    );
  }

  @override
  Future<List<AdoptionRequest>> getRequestsForAdopter(String adopterId) {
    return _dataSource.getRequestsForAdopter(adopterId);
  }

  @override
  Future<List<AdoptionRequest>> getRequestsForShelter(String shelterId) {
    return _dataSource.getRequestsForShelter(shelterId);
  }

  @override
  Future<AdoptionRequest> updateStatus({
    required String requestId,
    required String status,
  }) {
    return _dataSource.updateStatus(requestId: requestId, status: status);
  }

  @override
  Stream<AdoptionRequest> watchRequest(String requestId) {
    return _dataSource.watchRequest(requestId);
  }
}
