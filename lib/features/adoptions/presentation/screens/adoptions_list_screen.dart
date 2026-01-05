import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/adoption_request.dart';
import '../cubits/adoptions_cubit.dart';

class AdoptionsListScreen extends StatelessWidget {
  final String userId;
  final bool isShelter;

  const AdoptionsListScreen({
    super.key,
    required this.userId,
    required this.isShelter,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = AdoptionsCubit();
        if (isShelter) {
          cubit.loadForShelter(userId);
        } else {
          cubit.loadForAdopter(userId);
        }
        return cubit;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isShelter
              ? 'Solicitudes de tus mascotas'
              : 'Tus solicitudes de adopción'),
        ),
        body: BlocBuilder<AdoptionsCubit, AdoptionsState>(
          builder: (context, state) {
            if (state is AdoptionsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is AdoptionsError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            if (state is AdoptionsLoaded) {
              if (state.requests.isEmpty) {
                return const Center(child: Text('No hay solicitudes.'));
              }
              return ListView.builder(
                itemCount: state.requests.length,
                itemBuilder: (context, index) {
                  final req = state.requests[index];
                  return _AdoptionTile(
                    request: req,
                    isShelter: isShelter,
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

class _AdoptionTile extends StatelessWidget {
  final AdoptionRequest request;
  final bool isShelter;

  const _AdoptionTile({
    required this.request,
    required this.isShelter,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text('Mascota: ${request.petId}'),
      subtitle: Text('Estado: ${request.status}'),
      trailing: isShelter
          ? PopupMenuButton<String>(
              onSelected: (value) {
                context
                    .read<AdoptionsCubit>()
                    .changeStatus(request.id, value);
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'approved', child: Text('Aprobar')),
                PopupMenuItem(value: 'rejected', child: Text('Rechazar')),
              ],
            )
          : null,
    );
  }
}
