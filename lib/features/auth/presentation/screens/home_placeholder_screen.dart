import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:prueba2_petadopt/features/pets/presentation/screens/pets_list_screen.dart';
import 'package:prueba2_petadopt/features/pets/presentation/screens/manage_pets_screen.dart';
import 'package:prueba2_petadopt/features/adoptions/presentation/screens/adoptions_list_screen.dart';
import 'package:prueba2_petadopt/features/shelters_map/presentation/screens/shelters_map_screen.dart';
import 'package:prueba2_petadopt/features/chat_ai/presentation/screens/chat_ai_screen.dart';

import '../../domain/entities/app_user.dart';
import '../cubits/auth_cubit.dart';

class HomePlaceholderScreen extends StatelessWidget {
  final AppUser user;

  const HomePlaceholderScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final authCubit = context.read<AuthCubit>();
    final isShelter = user.role == 'shelter';

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PetAdopt'),
        actions: [
          IconButton(
            onPressed: authCubit.signOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF81C784),
                  child: const Icon(
                    Symbols.pets,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, ${user.name ?? 'usuario'}',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        isShelter ? 'Panel de refugio' : 'Panel de adoptante',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 4 / 3,
                children: [
                  if (!isShelter)
                    _HomeMenuCard(
                      icon: Symbols.pets,
                      title: 'Ver mascotas',
                      subtitle: 'Explora mascotas en adopción',
                      color: const Color(0xFFFFE0B2),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PetsListScreen(),
                          ),
                        );
                      },
                    ),
                  if (isShelter)
                    _HomeMenuCard(
                      icon: Symbols.add,
                      title: 'Registrar mascota',
                      subtitle: 'Publica nuevas mascotas',
                      color: const Color(0xFFFFF3E0),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ManagePetsScreen(
                              shelterId: user.id,
                            ),
                          ),
                        );
                      },
                    ),
                  _HomeMenuCard(
                    icon: Symbols.assignment,
                    title: 'Solicitudes',
                    subtitle: isShelter
                        ? 'Gestiona solicitudes de tus mascotas'
                        : 'Revisa tus solicitudes',
                    color: const Color(0xFFE8F5E9),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AdoptionsListScreen(
                            userId: user.id,
                            isShelter: isShelter,
                          ),
                        ),
                      );
                    },
                  ),
                  _HomeMenuCard(
                    icon: Symbols.map,
                    title: 'Mapa refugios',
                    subtitle: 'Encuentra refugios cercanos',
                    color: const Color(0xFFE3F2FD),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SheltersMapScreen(),
                        ),
                      );
                    },
                  ),
                  _HomeMenuCard(
                    icon: Symbols.smart_toy,
                    title: 'Asistente IA',
                    subtitle: 'Resuelve dudas sobre mascotas',
                    color: const Color(0xFFF3E5F5),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ChatAIScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeMenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _HomeMenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Card(
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Icon(
                  icon,
                  color: Colors.black54,
                  size: 28,
                ),
              ),
              const Spacer(),
              Text(
                title,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
