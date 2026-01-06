import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:prueba2_petadopt/features/pets/presentation/screens/manage_pets_screen.dart';
import 'package:prueba2_petadopt/features/adoptions/presentation/screens/adoptions_list_screen.dart';
import 'package:prueba2_petadopt/features/shelters_map/presentation/screens/shelters_map_screen.dart';
import 'package:prueba2_petadopt/features/chat_ai/presentation/screens/chat_ai_screen.dart';
import 'package:prueba2_petadopt/features/pets/presentation/cubits/pets_cubit.dart';
import 'package:prueba2_petadopt/features/pets/domain/entities/pet.dart';
import 'package:prueba2_petadopt/features/pets/presentation/screens/pet_detail_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:prueba2_petadopt/core/services/favorites_service.dart';

import '../../domain/entities/app_user.dart';
import '../cubits/auth_cubit.dart';
import 'profile_screen.dart';

class HomePlaceholderScreen extends StatefulWidget {
  final AppUser user;

  const HomePlaceholderScreen({super.key, required this.user});

  @override
  State<HomePlaceholderScreen> createState() => _HomePlaceholderScreenState();
}

class _HomePlaceholderScreenState extends State<HomePlaceholderScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authCubit = context.read<AuthCubit>();
    final isShelter = widget.user.role == 'shelter';

    final theme = Theme.of(context);

    final shelterScreens = [
      _ShelterHomeTab(shelterId: widget.user.id),
      _ShelterPetsTab(shelterId: widget.user.id),
      AdoptionsListScreen(userId: widget.user.id, isShelter: true),
      ProfileScreen(user: widget.user, isShelter: true),
    ];

    final adopterScreens = [
      _AdopterHomeTab(adopterId: widget.user.id),
      const SheltersMapScreen(),
      const ChatAIScreen(),
      AdoptionsListScreen(userId: widget.user.id, isShelter: false),
      ProfileScreen(user: widget.user, isShelter: false),
    ];

    final pages = isShelter ? shelterScreens : adopterScreens;

    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFFFF6B9D).withOpacity(0.1),
                  const Color(0xFF4ECDC4).withOpacity(0.1),
                ],
              ),
            ),
          ),
          title: Row(
            children: const [
              Icon(Icons.pets, color: Color(0xFFFF6B9D), size: 28),
              SizedBox(width: 8),
              Text(
                'PetAdopt',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: authCubit.signOut,
              icon: const Icon(Icons.logout_rounded, size: 24),
            ),
          ],
        ),
        body: pages[_currentIndex],
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF6B9D), Color(0xFF4ECDC4)],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white,
                          child: Icon(
                            isShelter ? Icons.home_work : Icons.person,
                            color: const Color(0xFFFF6B9D),
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hola, ${widget.user.name ?? 'usuario'}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isShelter
                                  ? '🏠 Panel de refugio'
                                  : '💙 Panel de adoptante',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF74849A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            BottomNavigationBar(
              currentIndex: _currentIndex,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: const Color(0xFFFF6B9D),
              unselectedItemColor: const Color(0xFF74849A),
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              items: isShelter
                  ? const [
                      BottomNavigationBarItem(
                        icon: Icon(Icons.dashboard),
                        label: 'Inicio',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.pets),
                        label: 'Mascotas',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.assignment),
                        label: 'Solicitudes',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.person),
                        label: 'Perfil',
                      ),
                    ]
                  : const [
                      BottomNavigationBarItem(
                        icon: Icon(Icons.home),
                        label: 'Inicio',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.map),
                        label: 'Mapa',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.smart_toy),
                        label: 'Chat IA',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.assignment),
                        label: 'Solicitudes',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.person),
                        label: 'Perfil',
                      ),
                    ],
            ),
          ],
        ),
      );
  }
}

class _AdopterHomeTab extends StatefulWidget {
  final String adopterId;

  const _AdopterHomeTab({required this.adopterId});

  @override
  State<_AdopterHomeTab> createState() => _AdopterHomeTabState();
}

class _AdopterHomeTabState extends State<_AdopterHomeTab> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PetsCubit()..loadAvailablePets(userId: widget.adopterId),
      child: Builder(
        builder: (innerContext) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre, especie o raza',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              innerContext.read<PetsCubit>().search('');
                              setState(() {});
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  ),
                  onChanged: (value) {
                    innerContext.read<PetsCubit>().search(value);
                    setState(() {});
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: BlocBuilder<PetsCubit, PetsState>(
                        builder: (context, state) {
                      final currentFilter =
                          state is PetsLoaded ? state.speciesFilter : null;
                      return DropdownButtonFormField<String?>(
                        value: currentFilter,
                        decoration: const InputDecoration(
                          labelText: 'Especie',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Todas')),
                          DropdownMenuItem(value: 'perro', child: Text('Perros')),
                          DropdownMenuItem(value: 'gato', child: Text('Gatos')),
                          DropdownMenuItem(
                              value: 'conejo', child: Text('Conejos')),
                          DropdownMenuItem(value: 'ave', child: Text('Aves')),
                        ],
                        onChanged: (value) {
                          innerContext.read<PetsCubit>().filterBySpecies(value);
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BlocBuilder<PetsCubit, PetsState>(
                    builder: (context, state) {
                      final loaded = state is PetsLoaded ? state : null;
                      final onlyFav = loaded?.onlyFavorites ?? false;
                      return FilterChip(
                        label: const Text('Solo favoritos'),
                        selected: onlyFav,
                        onSelected: (value) async {
                          await innerContext
                              .read<PetsCubit>()
                              .setOnlyFavorites(value);
                        },
                        selectedColor:
                            const Color(0xFFFF6B9D).withOpacity(0.15),
                        checkmarkColor: const Color(0xFFFF6B9D),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AdoptionsListScreen(
                      userId: widget.adopterId,
                      isShelter: false,
                      initialStatusFilter: 'approved',
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF4ECDC4).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF4ECDC4).withOpacity(0.4),
                  ),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.check_circle_outline,
                        color: Color(0xFF4ECDC4)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Ver tus mascotas adoptadas',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded,
                        size: 16, color: Color(0xFF4ECDC4)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: BlocBuilder<PetsCubit, PetsState>(
              builder: (context, state) {
                if (state is PetsLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is PetsError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                if (state is PetsLoaded) {
                  if (state.pets.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.search_off,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 24),
                            Text(
                              'No hay mascotas que coincidan',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Prueba con otro texto o cambia los filtros 🐾',
                              style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF74849A),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: state.pets.length,
                    itemBuilder: (context, index) {
                      final pet = state.pets[index];
                      return _PetCard(pet: pet);
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      );
        },
      ),
    );
  }
}

class _PetCard extends StatefulWidget {
  final Pet pet;

  const _PetCard({required this.pet});

  @override
  State<_PetCard> createState() => _PetCardState();
}

class _PetCardState extends State<_PetCard> {
  bool _isFavorite = false;
  bool _isLoadingFavorite = false;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _userId = Supabase.instance.client.auth.currentUser?.id;
    if (_userId != null) {
      _loadFavorite();
    }
  }

  Future<void> _loadFavorite() async {
    setState(() => _isLoadingFavorite = true);
    try {
      final value = await FavoritesService.isFavorite(
        userId: _userId!,
        petId: widget.pet.id,
      );
      if (mounted) {
        setState(() => _isFavorite = value);
      }
    } catch (_) {
      // silencioso; el corazón simplemente aparecerá vacío
    } finally {
      if (mounted) {
        setState(() => _isLoadingFavorite = false);
      }
    }
  }

  Future<void> _toggleFavorite() async {
    if (_userId == null || _isLoadingFavorite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inicia sesión como adoptante para guardar favoritos.'),
        ),
      );
      return;
    }
    setState(() => _isLoadingFavorite = true);
    try {
      final newValue = await FavoritesService.toggleFavorite(
        userId: _userId!,
        petId: widget.pet.id,
        currentlyFavorite: _isFavorite,
      );
      if (mounted) {
        setState(() => _isFavorite = newValue);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar favorito: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingFavorite = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pet = widget.pet;
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PetDetailScreen(pet: pet),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16.0),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: pet.imageUrl != null
                      ? Image.network(
                          pet.imageUrl!,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFFFF6B9D).withOpacity(0.3),
                                const Color(0xFF4ECDC4).withOpacity(0.3),
                              ],
                            ),
                          ),
                          child: const Icon(Icons.pets,
                              size: 64, color: Colors.white),
                        ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: _isLoadingFavorite
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation(Color(0xFFFF6B9D)),
                              ),
                            )
                          : Icon(
                              _isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 22,
                            ),
                      color: const Color(0xFFFF6B9D),
                      onPressed: _toggleFavorite,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          pet.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE8F0),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          pet.age != null ? '${pet.age} años' : 'N/D',
                          style: const TextStyle(
                            color: Color(0xFFFF6B9D),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.category_outlined,
                        size: 16,
                        color: const Color(0xFF74849A),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        pet.breed?.isNotEmpty == true
                            ? pet.breed!
                            : pet.species,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF74849A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 16,
                        color: const Color(0xFF74849A),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Cerca de ti',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF74849A),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: const Color(0xFFFF6B9D),
                      ),
                    ],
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

class _ShelterHomeTab extends StatelessWidget {
  final String shelterId;

  const _ShelterHomeTab({required this.shelterId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFF6B9D), Color(0xFFFFB6C1)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF6B9D).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.home_work,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Panel del refugio',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Gestiona tus mascotas y solicitudes desde aquí',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          FutureBuilder<_ShelterStatsData>(
            future: _loadShelterStats(shelterId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: LinearProgressIndicator(minHeight: 2),
                );
              }
              final stats = snapshot.data;
              if (stats == null) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Resumen',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _StatCard(
                        label: 'Mascotas',
                        value: stats.totalPets.toString(),
                        helper: 'publicadas',
                        color: const Color(0xFFFF6B9D),
                      ),
                      const SizedBox(width: 8),
                      _StatCard(
                        label: 'Pendientes',
                        value: stats.pendingRequests.toString(),
                        helper: 'solicitudes',
                        color: const Color(0xFFFFA07A),
                      ),
                      const SizedBox(width: 8),
                      _StatCard(
                        label: 'Adoptadas',
                        value: stats.adoptedPets.toString(),
                        helper: 'mascotas',
                        color: const Color(0xFF4ECDC4),
                        onTap: () {
                          final authState = context.read<AuthCubit>().state;
                          if (authState is Authenticated) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AdoptionsListScreen(
                                  userId: authState.user.id,
                                  isShelter: true,
                                  initialStatusFilter: 'approved',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              );
            },
          ),
          Text(
            'Acciones rápidas',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.pets,
                  title: 'Mascotas',
                  subtitle: 'Ver todas',
                  color: const Color(0xFF4ECDC4),
                  onTap: () {
                    final authState = context.read<AuthCubit>().state;
                    if (authState is Authenticated) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ManagePetsScreen(
                            shelterId: authState.user.id,
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.assignment,
                  title: 'Solicitudes',
                  subtitle: 'Revisar',
                  color: const Color(0xFFFFA07A),
                  onTap: () {
                    final authState = context.read<AuthCubit>().state;
                    if (authState is Authenticated) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AdoptionsListScreen(
                            userId: authState.user.id,
                            isShelter: true,
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: const Color(0xFF74849A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShelterStatsData {
  final int totalPets;
  final int pendingRequests;
  final int adoptedPets;

  const _ShelterStatsData({
    required this.totalPets,
    required this.pendingRequests,
    required this.adoptedPets,
  });
}

Future<_ShelterStatsData> _loadShelterStats(String shelterId) async {
  final client = Supabase.instance.client;

  final petsResponse = await client
      .from('pets')
      .select('id, status')
      .eq('shelter_id', shelterId);
  final petsList = (petsResponse as List<dynamic>)
      .map((e) => e as Map<String, dynamic>)
      .toList();
  final totalPets = petsList.length;
  final adoptedPets = petsList
      .where((p) => (p['status'] as String?) == 'adopted')
      .length;

  final pendingResponse = await client
      .from('adoption_requests')
      .select('id')
      .eq('shelter_id', shelterId)
      .eq('status', 'pending');
  final pendingRequests = (pendingResponse as List<dynamic>).length;

  return _ShelterStatsData(
    totalPets: totalPets,
    pendingRequests: pendingRequests,
    adoptedPets: adoptedPets,
  );
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String helper;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.helper,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final card = Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.25), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFF74849A),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            helper,
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFFB0B7C3),
            ),
          ),
        ],
      ),
    );

    final tappable = onTap == null
        ? card
        : InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: card,
          );

    return Expanded(child: tappable);
  }
}

class _ShelterPetsTab extends StatelessWidget {
  final String shelterId;

  const _ShelterPetsTab({required this.shelterId});

  @override
  Widget build(BuildContext context) {
    // Por ahora usamos la pantalla de registrar mascota como punto de entrada al CRUD
    return ManagePetsScreen(shelterId: shelterId);
  }
}
