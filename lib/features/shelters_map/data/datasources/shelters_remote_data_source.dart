import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/shelter_location.dart';

class SheltersRemoteDataSource {
  final SupabaseClient client;

  SheltersRemoteDataSource(this.client);

  Future<List<ShelterLocation>> getShelters() async {
    final response = await client
        .from('profiles')
        .select('id, name, lat, lng')
        .eq('role', 'shelter');

    return (response as List<dynamic>)
        .map((e) => e as Map<String, dynamic>)
        .map(
          (e) => ShelterLocation(
            id: e['id'] as String,
            name: e['name'] as String? ?? 'Refugio',
            lat: (e['lat'] as num).toDouble(),
            lng: (e['lng'] as num).toDouble(),
          ),
        )
        .toList();
  }
}
