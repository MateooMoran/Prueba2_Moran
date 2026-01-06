import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:prueba2_petadopt/core/services/location_service.dart';
import '../../domain/entities/shelter_location.dart';
import '../cubits/shelters_map_cubit.dart';

class SheltersMapScreen extends StatefulWidget {
  const SheltersMapScreen({super.key});

  @override
  State<SheltersMapScreen> createState() => _SheltersMapScreenState();
}

class _SheltersMapScreenState extends State<SheltersMapScreen> {
  LatLng? _current;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final pos = await LocationService.getCurrentPosition();
    if (!mounted) return;
    setState(() {
      if (pos != null) {
        _current = LatLng(pos.latitude, pos.longitude);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SheltersMapCubit()..loadShelters(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Refugios cercanos')),
        body: BlocBuilder<SheltersMapCubit, SheltersMapState>(
          builder: (context, state) {
            final center = _current ?? const LatLng(0, 0);

            if (state is SheltersMapLoading && _current == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_current == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.location_off, size: 48, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'No pudimos obtener tu ubicación.',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Revisa que el GPS esté encendido y que la app tenga permiso de ubicación.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            // Si no hay refugios desde BD, creamos dos de ejemplo cerca del usuario
            final shelters = (state is SheltersMapLoaded)
                ? state.shelters
                : <ShelterLocation>[];

            final effectiveShelters = <ShelterLocation>[];
            if (shelters.isNotEmpty) {
              effectiveShelters.addAll(shelters);
            } else {
              effectiveShelters.addAll([
                ShelterLocation(
                  id: 'demo1',
                  name: 'Refugio Patitas Felices',
                  lat: _current!.latitude + 0.01,
                  lng: _current!.longitude + 0.01,
                ),
                ShelterLocation(
                  id: 'demo2',
                  name: 'Huellitas del Sur',
                  lat: _current!.latitude - 0.01,
                  lng: _current!.longitude - 0.01,
                ),
              ]);
            }

            final distance = Distance();

            return Column(
              children: [
                Expanded(
                  flex: 2,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: center,
                      initialZoom: 13,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c'],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _current!,
                            width: 36,
                            height: 36,
                            child: const Icon(
                              Icons.my_location,
                              color: Colors.blueAccent,
                            ),
                          ),
                          for (final s in effectiveShelters)
                            Marker(
                              point: LatLng(s.lat, s.lng),
                              width: 40,
                              height: 40,
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.red,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: ListView.builder(
                    itemCount: effectiveShelters.length,
                    itemBuilder: (context, index) {
                      final s = effectiveShelters[index];
                      final meters = distance(
                        _current!,
                        LatLng(s.lat, s.lng),
                      );
                      final km = (meters / 1000).toStringAsFixed(1);
                      return ListTile(
                        leading: const Icon(Icons.home_work),
                        title: Text(s.name),
                        subtitle: Text('$km km de distancia (aprox.)'),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
