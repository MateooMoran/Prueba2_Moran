import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<AppUser?> getCurrentUser();
  Future<AppUser?> signInWithGoogle();
  Future<AppUser?> signUpWithEmail(
    String email,
    String password,
    String name,
    String role,
  );
  Future<AppUser?> signInWithEmail(
    String email,
    String password,
  );
  Future<void> signOut();
}
