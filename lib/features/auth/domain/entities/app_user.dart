class AppUser {
  final String id;
  final String? email;
  final String? name;
  final String? avatarUrl;
  final String? role; // 'adopter' | 'shelter'

  const AppUser({
    required this.id,
    this.email,
    this.name,
    this.avatarUrl,
    this.role,
  });
}
