import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/pets_cubit.dart';

class PetsListScreen extends StatelessWidget {
  const PetsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PetsCubit()..loadAvailablePets(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Mascotas en adopción')),
        body: BlocBuilder<PetsCubit, PetsState>(
          builder: (context, state) {
            if (state is PetsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is PetsError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            if (state is PetsLoaded) {
              if (state.pets.isEmpty) {
                return const Center(child: Text('No hay mascotas disponibles.'));
              }
              return ListView.builder(
                itemCount: state.pets.length,
                itemBuilder: (context, index) {
                  final pet = state.pets[index];
                  return ListTile(
                    leading: pet.imageUrl != null
                        ? Image.network(pet.imageUrl!, width: 56, height: 56, fit: BoxFit.cover)
                        : const CircleAvatar(child: Icon(Icons.pets)),
                    title: Text(pet.name),
                    subtitle: Text(pet.species),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
