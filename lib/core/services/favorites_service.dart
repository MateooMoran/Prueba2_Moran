import 'package:supabase_flutter/supabase_flutter.dart';

class FavoritesService {
  static SupabaseClient get _client => Supabase.instance.client;

  static Future<bool> isFavorite({required String userId, required String petId}) async {
    final response = await _client
        .from('favorites')
        .select('pet_id')
        .eq('user_id', userId)
        .eq('pet_id', petId)
        .maybeSingle();

    return response != null;
  }

  static Future<bool> toggleFavorite({
    required String userId,
    required String petId,
    required bool currentlyFavorite,
  }) async {
    if (currentlyFavorite) {
      await _client
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('pet_id', petId);
      return false;
    } else {
      await _client.from('favorites').insert({
        'user_id': userId,
        'pet_id': petId,
      });
      return true;
    }
  }

  static Future<List<String>> getFavoritePetIds({required String userId}) async {
    final response = await _client
        .from('favorites')
        .select('pet_id')
        .eq('user_id', userId);

    final list = response as List<dynamic>;
    return list
        .map((item) => (item as Map<String, dynamic>)['pet_id'] as String)
        .toList();
  }
}
