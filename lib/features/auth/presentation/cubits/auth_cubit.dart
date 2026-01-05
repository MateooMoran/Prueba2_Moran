import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthLoading()) {
    _repository = AuthRepositoryImpl();
  }

  late final AuthRepository _repository;

  Future<void> init() async {
    emit(AuthLoading());
    final user = await _repository.getCurrentUser();
    if (user != null) {
      emit(Authenticated(user));
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    final user = await _repository.signInWithGoogle();
    if (user != null) {
      emit(Authenticated(user));
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    emit(Unauthenticated());
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    emit(AuthLoading());
    final user = await _repository.signUpWithEmail(
      email,
      password,
      name,
      role,
    );
    if (user != null) {
      emit(Authenticated(user));
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    final user = await _repository.signInWithEmail(email, password);
    if (user != null) {
      emit(Authenticated(user));
    } else {
      emit(Unauthenticated());
    }
  }
}
