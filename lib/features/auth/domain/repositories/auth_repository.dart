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
  Future<void> resetPassword(String email);
  Future<void> updatePassword(String newPassword);
  Future<AppUser?> updateProfile({
    String? name,
    String? avatarUrl,
    double? latitude,
    double? longitude,
    String? description,
    String? phone,
    String? role,
  });
}
