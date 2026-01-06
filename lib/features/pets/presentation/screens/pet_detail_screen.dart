import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:prueba2_petadopt/core/services/location_service.dart';
import '../../../adoptions/data/repositories/adoptions_repository_impl.dart';
import '../../data/datasources/pets_remote_data_source.dart';
import '../../domain/entities/pet.dart';

class PetDetailScreen extends StatefulWidget {
  final Pet pet;

  const PetDetailScreen({super.key, required this.pet});

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  Future<_ShelterInfo>? _shelterFuture;
  Future<List<String>>? _imagesFuture;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _shelterFuture = _loadShelterInfo();
    _imagesFuture = _loadImages();
  }

  Future<_ShelterInfo> _loadShelterInfo() async {
    try {
      final client = Supabase.instance.client;
      final profile = await client
          .from('profiles')
          .select('name, lat, lng, phone')
          .eq('id', widget.pet.shelterId)
          .maybeSingle();

      String shelterName = 'Refugio sin nombre';
      double? shelterLat;
      double? shelterLng;
      String? phone;

      if (profile != null) {
        final map = Map<String, dynamic>.from(profile as Map);
        shelterName = (map['name'] as String?)?.isNotEmpty == true
            ? map['name'] as String
            : shelterName;
        shelterLat = (map['lat'] as num?)?.toDouble();
        shelterLng = (map['lng'] as num?)?.toDouble();
        phone = map['phone'] as String?;
      }

      double? distanceKm;
      if (shelterLat != null && shelterLng != null) {
        final pos = await LocationService.getCurrentPosition();
        if (pos != null) {
          final meters = Geolocator.distanceBetween(
            pos.latitude,
            pos.longitude,
            shelterLat,
            shelterLng,
          );
          distanceKm = meters / 1000.0;
        }
      }

      return _ShelterInfo(name: shelterName, phone: phone, distanceKm: distanceKm);
    } catch (_) {
      return const _ShelterInfo(name: 'Refugio', phone: null, distanceKm: null);
    }
  }

  Future<List<String>> _loadImages() async {
    try {
      final dataSource = PetsRemoteDataSource(Supabase.instance.client);
      final images = await dataSource.getPetImages(widget.pet.id);

      if (images.isNotEmpty) {
        // Ya hay imágenes en la tabla pet_images
        return images;
      }

      // Fallback: usar la imagen principal si existe
      if (widget.pet.imageUrl != null) {
        return [widget.pet.imageUrl!];
      }

      return const [];
    } catch (_) {
      // En caso de error, al menos mostrar la imagen principal si existe
      if (widget.pet.imageUrl != null) {
        return [widget.pet.imageUrl!];
      }
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pet = widget.pet;

    return Scaffold(
      appBar: AppBar(
        title: Text(pet.name),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FutureBuilder<List<String>>(
              future: _imagesFuture,
              builder: (context, snapshot) {
                final images = snapshot.data ?? const <String>[];

                if (snapshot.connectionState == ConnectionState.waiting && images.isEmpty) {
                  return const SizedBox(
                    height: 260,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (images.isEmpty) {
                  return SizedBox(
                    height: 260,
                    child: Container(
                      color: const Color(0xFFFFE0B2),
                      child: const Center(
                        child: Icon(Icons.pets, size: 72, color: Colors.white),
                      ),
                    ),
                  );
                }

                return SizedBox(
                  height: 260,
                  child: Stack(
                    children: [
                      PageView.builder(
                        itemCount: images.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentImageIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return Image.network(
                            images[index],
                            fit: BoxFit.cover,
                            width: double.infinity,
                          );
                        },
                      ),
                      if (images.length > 1)
                        Positioned(
                          bottom: 8,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              images.length,
                              (index) => Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: index == _currentImageIndex
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.5),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          pet.name,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: pet.status == 'available'
                              ? const Color(0xFFE0F7FA)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              pet.status == 'available'
                                  ? Icons.check_circle
                                  : Icons.pets,
                              size: 16,
                              color: pet.status == 'available'
                                  ? const Color(0xFF00ACC1)
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              pet.status == 'available'
                                  ? 'Disponible'
                                  : 'No disponible',
                              style: TextStyle(
                                fontSize: 12,
                                color: pet.status == 'available'
                                    ? const Color(0xFF00ACC1)
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pet.breed?.isNotEmpty == true
                        ? '${pet.species} · ${pet.breed}'
                        : pet.species,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pet.age != null ? '${pet.age} años' : 'Edad no indicada',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  if (pet.description != null &&
                      pet.description!.isNotEmpty) ...[
                    Text('Descripción', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(pet.description!),
                    const SizedBox(height: 16),
                  ],
                  Text('Refugio', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  FutureBuilder<_ShelterInfo>(
                    future: _shelterFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Text('Cargando información del refugio...');
                      }
                      final info = snapshot.data;
                      if (info == null) {
                        return const Text('Refugio');
                      }
                      final distanceText = info.distanceKm != null
                          ? ' · a ${info.distanceKm!.toStringAsFixed(1)} km de ti'
                          : '';
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            info.name + distanceText,
                            style: theme.textTheme.bodyMedium,
                          ),
                          if (info.phone != null && info.phone!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                'Teléfono: ${info.phone}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () async {
                final userId = Supabase.instance.client.auth.currentUser?.id;
                if (userId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Debes iniciar sesión para solicitar una adopción.'),
                    ),
                  );
                  return;
                }

                try {
                  final repo = AdoptionsRepositoryImpl();
                  await repo.createRequest(
                    petId: pet.id,
                    adopterId: userId,
                    shelterId: pet.shelterId,
                  );

                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Solicitud de adopción enviada correctamente.'),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error al crear la solicitud: $e'),
                    ),
                  );
                }
              },
              child: const Text('Solicitar adopción'),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShelterInfo {
  final String name;
  final String? phone;
  final double? distanceKm;

  const _ShelterInfo({required this.name, this.phone, this.distanceKm});
}

