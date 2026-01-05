import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/adoption_request.dart';
import '../models/adoption_request_model.dart';

class AdoptionsRemoteDataSource {
  final SupabaseClient client;

  AdoptionsRemoteDataSource(this.client);

  Future<AdoptionRequest> createRequest({
    required String petId,
    required String adopterId,
    required String shelterId,
  }) async {
    final model = AdoptionRequestModel(
      id: '',
      petId: petId,
      adopterId: adopterId,
      shelterId: shelterId,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    final response = await client
        .from('adoption_requests')
        .insert({
          'pet_id': model.petId,
          'adopter_id': model.adopterId,
          'shelter_id': model.shelterId,
          'status': model.status,
        })
        .select()
        .single();
    return AdoptionRequestModel.fromMap(response as Map<String, dynamic>);
  }

  Future<List<AdoptionRequest>> getRequestsForAdopter(String adopterId) async {
    final response = await client
        .from('adoption_requests')
        .select()
        .eq('adopter_id', adopterId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => AdoptionRequestModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<AdoptionRequest>> getRequestsForShelter(String shelterId) async {
    final response = await client
        .from('adoption_requests')
        .select()
        .eq('shelter_id', shelterId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((e) => AdoptionRequestModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<AdoptionRequest> updateStatus({
    required String requestId,
    required String status,
  }) async {
    final response = await client
        .from('adoption_requests')
        .update({'status': status})
        .eq('id', requestId)
        .select()
        .single();
    return AdoptionRequestModel.fromMap(response as Map<String, dynamic>);
  }

  Stream<AdoptionRequest> watchRequest(String requestId) {
    final stream = client
        .from('adoption_requests')
        .stream(primaryKey: ['id'])
        .eq('id', requestId);

    return stream.map((events) {
      if (events.isEmpty) {
        throw StateError('Solicitud no encontrada');
      }
      return AdoptionRequestModel.fromMap(events.first as Map<String, dynamic>);
    });
  }
}
