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
    final list = (response as List<dynamic>)
        .map((e) => AdoptionRequestModel.fromMap(e as Map<String, dynamic>))
        .toList();

    return _attachDetails(list);
  }

  Future<List<AdoptionRequest>> getRequestsForShelter(String shelterId) async {
    final response = await client
        .from('adoption_requests')
        .select()
        .eq('shelter_id', shelterId)
        .order('created_at', ascending: false);
    final list = (response as List<dynamic>)
        .map((e) => AdoptionRequestModel.fromMap(e as Map<String, dynamic>))
        .toList();

    return _attachDetails(list);
  }

  Future<List<AdoptionRequest>> _attachDetails(
    List<AdoptionRequestModel> base,
  ) async {
    if (base.isEmpty) return base;

    final petIds = base.map((e) => e.petId).toSet().toList();
    final shelterIds = base.map((e) => e.shelterId).toSet().toList();
    final adopterIds = base.map((e) => e.adopterId).toSet().toList();

    final petsResponse = await client
        .from('pets')
        .select('id, name, image_url')
        .inFilter('id', petIds);
    final sheltersResponse = await client
        .from('profiles')
        .select('id, name, email')
        .inFilter('id', shelterIds);
    final adoptersResponse = await client
        .from('profiles')
        .select('id, name, email')
        .inFilter('id', adopterIds);

    final petsMap = <String, Map<String, dynamic>>{};
    for (final item in petsResponse as List<dynamic>) {
      final map = item as Map<String, dynamic>;
      petsMap[map['id'] as String] = map;
    }

    final sheltersMap = <String, Map<String, dynamic>>{};
    for (final item in sheltersResponse as List<dynamic>) {
      final map = item as Map<String, dynamic>;
      sheltersMap[map['id'] as String] = map;
    }

    final adoptersMap = <String, Map<String, dynamic>>{};
    for (final item in adoptersResponse as List<dynamic>) {
      final map = item as Map<String, dynamic>;
      adoptersMap[map['id'] as String] = map;
    }

    return base
        .map(
          (req) {
            String? _displayName(Map<String, dynamic>? profile) {
              if (profile == null) return null;
              final name = (profile['name'] as String?)?.trim();
              if (name != null && name.isNotEmpty) return name;
              final email = (profile['email'] as String?)?.trim();
              if (email != null && email.isNotEmpty) {
                return email.split('@').first;
              }
              final id = profile['id'] as String?;
              return id != null && id.length >= 6 ? id.substring(0, 6) : id;
            }

            final petMap = petsMap[req.petId];
            final shelterProfile = sheltersMap[req.shelterId];
            final adopterProfile = adoptersMap[req.adopterId];

            return AdoptionRequestModel(
              id: req.id,
              petId: req.petId,
              adopterId: req.adopterId,
              shelterId: req.shelterId,
              status: req.status,
              createdAt: req.createdAt,
              petName: petMap?['name'] as String?,
              petImageUrl: petMap?['image_url'] as String?,
              shelterName: _displayName(shelterProfile),
              adopterName: _displayName(adopterProfile),
            );
          },
        )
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

    final model = AdoptionRequestModel.fromMap(response as Map<String, dynamic>);

    // Si se aprueba la solicitud, marcar la mascota como adoptada
    if (status == 'approved') {
      try {
        await client
            .from('pets')
            .update({'status': 'adopted'})
            .eq('id', model.petId);
      } catch (_) {
        // Si falla, no rompemos el flujo principal
      }
    }

    return model;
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
