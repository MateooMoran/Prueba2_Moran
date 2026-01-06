import 'package:flutter/foundation.dart';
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
    // En web seguimos usando la página de Vercel;
    // en móvil usamos un deep link nativo para volver a la app.
    final redirectUrl = kIsWeb
        ? 'https://petadopt-rho.vercel.app'
        : 'petadopt://auth-callback';

    final result = await client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectUrl,
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
    
    if (!result) {
      throw Exception('No se pudo iniciar el flujo de autenticación con Google');
    }
    
    // Retornar null por ahora, la sesión se manejará vía authStateChanges
    return null;
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(
      email,
      redirectTo: 'https://petadopt-rho.vercel.app?type=recovery',
    );
  }

  Future<void> updatePassword(String newPassword) async {
    await client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  Future<AppUser?> updateProfile({
    String? name,
    String? avatarUrl,
    double? latitude,
    double? longitude,
    String? description,
    String? phone,
    String? role,
  }) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return null;

    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    if (latitude != null) updates['lat'] = latitude;
    if (longitude != null) updates['lng'] = longitude;
    if (description != null) updates['description'] = description;
    if (phone != null) updates['phone'] = phone;
    if (role != null) updates['role'] = role;

    await client.from('profiles').update(updates).eq('id', userId);

    final response = await client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    return AppUserModel.fromJson(response);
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
      emailRedirectTo: 'https://petadopt-rho.vercel.app',
      data: {
        'full_name': name,
        'role': role, // Guardar rol en metadata para usarlo después
      },
    );

    final user = response.user;
    if (user == null) {
      return null;
    }

    // Retornar el perfil con los datos del registro
    // El trigger de la BD creará el perfil automáticamente
    return AppUserModel(
      id: user.id,
      email: user.email,
      name: name,
      avatarUrl: user.userMetadata?['avatar_url'] as String?,
      role: role,
    );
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
      // Crear perfil nuevo solo si no existe
      data = {
        'id': user.id,
        'email': user.email,
        'name': user.userMetadata?['full_name'] ?? user.email,
        'avatar_url': user.userMetadata?['avatar_url'],
        // No fijamos rol por defecto aquí; si el perfil se crea
        // manualmente, comenzará sin rol y la app pedirá elegirlo.
      };
      await client.from('profiles').insert(data);
    } else {
      // Perfil existe, usar los datos de la base de datos
      data = Map<String, dynamic>.from(response);
    }

    // Asegurar que tenemos id y email actuales
    data['id'] = user.id;
    data['email'] = user.email ?? data['email'];

    return AppUserModel.fromMap(data);
  }
}
