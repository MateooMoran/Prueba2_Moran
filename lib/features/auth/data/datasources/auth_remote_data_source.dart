import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/app_user.dart';
import '../models/app_user_model.dart';

class AuthRemoteDataSource {
  final SupabaseClient client;

  AuthRemoteDataSource(this.client);

  Future<AppUser?> getCurrentUser() async {
    final user = client.auth.currentUser;
    if (user == null) return null;

    final profile = await _getOrCreateProfile(user);
    return profile;
  }

  Future<AppUser?> signInWithGoogle() async {
    await client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: null,
    );
    // En apps móviles, Supabase maneja el flujo externo y devuelve sesión.
    final user = client.auth.currentUser;
    if (user == null) return null;
    final profile = await _getOrCreateProfile(user);
    return profile;
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  Future<AppUser?> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': name,
      },
    );

    final user = response.user;
    if (user == null) return null;

    await client.from('profiles').insert({
      'id': user.id,
      'email': user.email,
      'name': name,
      'avatar_url': user.userMetadata?['avatar_url'],
      'role': role,
    });

    return _getOrCreateProfile(user);
  }

  Future<AppUser?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = response.user;
    if (user == null) return null;

    final profile = await _getOrCreateProfile(user);
    return profile;
  }

  Future<AppUser> _getOrCreateProfile(User user) async {
    final response = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    Map<String, dynamic> data;
    if (response == null) {
      data = {
        'id': user.id,
        'email': user.email,
        'name': user.userMetadata?['full_name'] ?? user.email,
        'avatar_url': user.userMetadata?['avatar_url'],
        'role': null,
      };
      await client.from('profiles').insert(data);
    } else {
      data = response as Map<String, dynamic>;
    }

    data['id'] = user.id;
    data['email'] = user.email;

    return AppUserModel.fromMap(data);
  }
}
