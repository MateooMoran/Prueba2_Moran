import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/pets_cubit.dart';

class PetsListScreen extends StatefulWidget {
  const PetsListScreen({super.key});

  @override
  State<PetsListScreen> createState() => _PetsListScreenState();
}

class _PetsListScreenState extends State<PetsListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PetsCubit()..loadAvailablePets(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Mascotas en adopción')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Buscar mascotas',
                  hintText: 'Nombre, especie, raza...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            context.read<PetsCubit>().search('');
                          },
                        )
                      : null,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) {
                  context.read<PetsCubit>().search(value);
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
                        final currentFilter = state is PetsLoaded ? state.speciesFilter : null;
                        return DropdownButtonFormField<String?>(
                          value: currentFilter,
                          decoration: const InputDecoration(
                            labelText: 'Filtrar por especie',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: const [
                            DropdownMenuItem(value: null, child: Text('Todas')),
                            DropdownMenuItem(value: 'perro', child: Text('Perros')),
                            DropdownMenuItem(value: 'gato', child: Text('Gatos')),
                            DropdownMenuItem(value: 'conejo', child: Text('Conejos')),
                            DropdownMenuItem(value: 'ave', child: Text('Aves')),
                          ],
                          onChanged: (value) {
                            context.read<PetsCubit>().filterBySpecies(value);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BlocBuilder<PetsCubit, PetsState>(
                      builder: (context, state) {
                        final currentSort = state is PetsLoaded ? state.sortBy ?? 'name' : 'name';
                        return DropdownButtonFormField<String>(
                          value: currentSort,
                          decoration: const InputDecoration(
                            labelText: 'Ordenar por',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'name', child: Text('Nombre')),
                            DropdownMenuItem(value: 'age', child: Text('Edad')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              context.read<PetsCubit>().sortBy(value);
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No se encontraron mascotas', style: TextStyle(fontSize: 16)),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      itemCount: state.pets.length,
                      itemBuilder: (context, index) {
                        final pet = state.pets[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: ListTile(
                            leading: pet.imageUrl != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      pet.imageUrl!,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : const CircleAvatar(child: Icon(Icons.pets)),
                            title: Text(pet.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${pet.species}${pet.breed != null ? ' - ${pet.breed}' : ''}'),
                                if (pet.age != null) Text('${pet.age} años'),
                              ],
                            ),
                            isThreeLine: pet.age != null,
                          ),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
