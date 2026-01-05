import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl()
      : _dataSource = AuthRemoteDataSource(Supabase.instance.client);

  final AuthRemoteDataSource _dataSource;

  @override
  Future<AppUser?> getCurrentUser() {
    return _dataSource.getCurrentUser();
  }

  @override
  Future<AppUser?> signInWithGoogle() {
    return _dataSource.signInWithGoogle();
  }

  @override
  Future<AppUser?> signUpWithEmail(
    String email,
    String password,
    String name,
    String role,
  ) {
    return _dataSource.signUpWithEmail(
      email: email,
      password: password,
      name: name,
      role: role,
    );
  }

  @override
  Future<AppUser?> signInWithEmail(
    String email,
    String password,
  ) {
    return _dataSource.signInWithEmail(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() {
    return _dataSource.signOut();
  }
}
