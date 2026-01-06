import '../../domain/entities/app_user.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    super.email,
    super.name,
    super.avatarUrl,
    super.role,
    super.latitude,
    super.longitude,
    super.description,
    super.phone,
  });

  factory AppUserModel.fromMap(Map<String, dynamic> map) {
    return AppUserModel(
      id: map['id'] as String,
      email: map['email'] as String?,
      name: map['name'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      role: map['role'] as String?,
      latitude: (map['lat'] as num?)?.toDouble(),
      longitude: (map['lng'] as num?)?.toDouble(),
      description: map['description'] as String?,
      phone: map['phone'] as String?,
    );
  }

  factory AppUserModel.fromJson(Map<String, dynamic> json) => AppUserModel.fromMap(json);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'avatar_url': avatarUrl,
      'role': role,
      'lat': latitude,
      'lng': longitude,
      'description': description,
      'phone': phone,
    };
  }
}
