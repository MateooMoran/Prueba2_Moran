import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:prueba2_petadopt/core/services/location_service.dart';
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
            return FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: 13,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c'],
                ),
                if (state is SheltersMapLoaded)
                  MarkerLayer(
                    markers: [
                      for (final s in state.shelters)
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
            );
          },
        ),
      ),
    );
  }
}
