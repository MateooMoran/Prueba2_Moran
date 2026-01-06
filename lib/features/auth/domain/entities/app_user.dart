class AppUser {
  final String id;
  final String? email;
  final String? name;
  final String? avatarUrl;
  final String? role; // 'adopter' | 'shelter'
  final double? latitude;
  final double? longitude;
  final String? description;
    final String? phone;

  const AppUser({
    required this.id,
    this.email,
    this.name,
    this.avatarUrl,
    this.role,
    this.latitude,
    this.longitude,
    this.description,
    this.phone,
  });
}
