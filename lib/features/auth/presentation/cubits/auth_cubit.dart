import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthLoading()) {
    _repository = AuthRepositoryImpl();
    _setupAuthListener();
  }

  late final AuthRepository _repository;
  StreamSubscription? _authSubscription;

  void _setupAuthListener() {
    // Escuchar cambios en el estado de autenticación
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      if (event == AuthChangeEvent.signedIn) {
        // Usuario autenticado, refrescar estado
        init();
      } else if (event == AuthChangeEvent.signedOut) {
        emit(const Unauthenticated());
      }
    });
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }

  String _mapErrorToMessage(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('email_not_confirmed') || text.contains('email not confirmed')) {
      return 'Tu correo aún no está confirmado. Revisa tu bandeja de entrada y confirma tu cuenta para poder iniciar sesión.';
    }
    if (text.contains('invalid login credentials') || text.contains('invalid_credentials') || text.contains('invalid password')) {
      return 'Correo o contraseña incorrectos. Verifica tus datos e intenta nuevamente.';
    }
    if (text.contains('user not found') || text.contains('email not found')) {
      return 'No existe una cuenta con este correo. Verifica el correo o regístrate.';
    }
    if (text.contains('no address associated') || text.contains('failed host lookup') || text.contains('socketexception')) {
      return 'Error de conexión a internet. Verifica tu conexión y vuelve a intentar.';
    }
    if (text.contains('email already') || text.contains('user already registered')) {
      return 'Este correo ya está registrado. Intenta iniciar sesión.';
    }
    if (text.contains('password') && text.contains('weak')) {
      return 'La contraseña es muy débil. Debe tener al menos 6 caracteres.';
    }
    if (text.contains('network') || text.contains('connection') || text.contains('timeout')) {
      return 'Error de conexión. Verifica tu internet e intenta nuevamente.';
    }
    return 'Error de autenticación: ${error.toString()}';
  }

  Future<void> init() async {
    emit(AuthLoading());
    try {
      final user = await _repository.getCurrentUser();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(const Unauthenticated());
      }
    } catch (e) {
      emit(Unauthenticated(message: _mapErrorToMessage(e)));
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      await _repository.signInWithGoogle();
      // No cambiamos el estado aquí, el listener se encargará cuando la sesión se active
      // Solo mostramos un mensaje de que se abrió el navegador
      emit(const Unauthenticated(
        message: 'Se abrió el navegador para iniciar sesión con Google. Completa el proceso y regresa a la app.',
      ));
    } catch (e) {
      emit(Unauthenticated(message: _mapErrorToMessage(e)));
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    emit(const Unauthenticated());
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    emit(AuthLoading());
    try {
      await _repository.signUpWithEmail(
        email,
        password,
        name,
        role,
      );
      // No iniciamos sesión automáticamente: pedimos confirmación de correo.
      emit(const Unauthenticated(
        message:
            'Registro exitoso. Te hemos enviado un correo de confirmación. Confirma tu cuenta antes de iniciar sesión.',
      ));
    } catch (e) {
      emit(Unauthenticated(message: _mapErrorToMessage(e)));
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final user = await _repository.signInWithEmail(email, password);
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(const Unauthenticated(
          message: 'Correo o contraseña incorrectos.',
        ));
      }
    } catch (e) {
      emit(Unauthenticated(message: _mapErrorToMessage(e)));
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _repository.resetPassword(email);
      emit(const Unauthenticated(
        message: 'Se ha enviado un correo para restablecer tu contraseña. Revisa tu bandeja de entrada.',
      ));
    } catch (e) {
      emit(Unauthenticated(message: 'Error al enviar correo de recuperación: ${e.toString()}'));
    }
  }

  Future<void> updatePassword(String newPassword) async {
    emit(AuthLoading());
    try {
      await _repository.updatePassword(newPassword);
      final user = await _repository.getCurrentUser();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(const Unauthenticated(message: 'Contraseña actualizada, pero hubo un problema al obtener el usuario'));
      }
    } catch (e) {
      emit(Unauthenticated(message: 'Error al actualizar contraseña: ${e.toString()}'));
    }
  }

  Future<void> updateProfile({
    String? name,
    String? avatarUrl,
    double? latitude,
    double? longitude,
    String? description,
    String? phone,
    String? role,
  }) async {
    emit(AuthLoading());
    try {
      final updatedUser = await _repository.updateProfile(
        name: name,
        avatarUrl: avatarUrl,
        latitude: latitude,
        longitude: longitude,
        description: description,
        phone: phone,
        role: role,
      );
      if (updatedUser != null) {
        emit(Authenticated(updatedUser));
      } else {
        emit(const Unauthenticated(message: 'Error al actualizar perfil'));
      }
    } catch (e) {
      emit(Unauthenticated(message: 'Error al actualizar perfil: ${e.toString()}'));
    }
  }
}
