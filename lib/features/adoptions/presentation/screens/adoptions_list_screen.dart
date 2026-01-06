import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/adoption_request.dart';
import '../cubits/adoptions_cubit.dart';

class AdoptionsListScreen extends StatefulWidget {
  final String userId;
  final bool isShelter;
  final String initialStatusFilter; // all | pending | rejected | approved

  const AdoptionsListScreen({
    super.key,
    required this.userId,
    required this.isShelter,
    this.initialStatusFilter = 'all',
  });

  @override
  State<AdoptionsListScreen> createState() => _AdoptionsListScreenState();
}

class _AdoptionsListScreenState extends State<AdoptionsListScreen> {
  // all | pending | rejected | approved
  late String _statusFilter;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _statusFilter = widget.initialStatusFilter;
  }

  @override
  Widget build(BuildContext context) {
    final isShelter = widget.isShelter;
    return BlocProvider(
      create: (_) {
        final cubit = AdoptionsCubit();
        if (isShelter) {
          cubit.loadForShelter(widget.userId);
        } else {
          cubit.loadForAdopter(widget.userId);
        }
        return cubit;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isShelter
              ? 'Solicitudes de tus mascotas'
              : 'Tus solicitudes de adopción'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: TextField(
                decoration: InputDecoration(
                  hintText: widget.isShelter
                      ? 'Buscar por mascota o solicitante'
                      : 'Buscar por mascota o refugio',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 0,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.trim().toLowerCase();
                  });
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _StatusFilterButton(
                      label: 'Todas',
                      selected: _statusFilter == 'all',
                      onTap: () => setState(() => _statusFilter = 'all'),
                    ),
                    _StatusFilterButton(
                      label: 'Pendientes',
                      selected: _statusFilter == 'pending',
                      onTap: () => setState(() => _statusFilter = 'pending'),
                    ),
                    _StatusFilterButton(
                      label: 'Rechazadas',
                      selected: _statusFilter == 'rejected',
                      onTap: () => setState(() => _statusFilter = 'rejected'),
                    ),
                    _StatusFilterButton(
                      label: 'Aprobadas',
                      selected: _statusFilter == 'approved',
                      onTap: () => setState(() => _statusFilter = 'approved'),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<AdoptionsCubit, AdoptionsState>(
                builder: (context, state) {
                  if (state is AdoptionsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is AdoptionsError) {
                    return Center(child: Text('Error: ${state.message}'));
                  }
                  if (state is AdoptionsLoaded) {
                    final filtered = state.requests.where((req) {
                      if (_statusFilter == 'pending') {
                        return req.status == 'pending';
                      }
                      if (_statusFilter == 'rejected') {
                        return req.status == 'rejected';
                      }
                      if (_statusFilter == 'approved') {
                        return req.status == 'approved';
                      }
                      return true; // all
                    }).toList();

                    final query = _searchQuery;
                    final searched = query.isEmpty
                        ? filtered
                        : filtered.where((req) {
                            final petName = (req.petName ?? '')
                                .toLowerCase();
                            final otherName = (widget.isShelter
                                    ? (req.adopterName ?? '')
                                    : (req.shelterName ?? ''))
                                .toLowerCase();
                            return petName.contains(query) ||
                                otherName.contains(query);
                          }).toList();

                    if (searched.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text('No hay solicitudes para este filtro.'),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: searched.length,
                      itemBuilder: (context, index) {
                        final req = searched[index];
                        return _AdoptionCard(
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
          ],
        ),
      ),
    );
  }
}

class _StatusFilterButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusFilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFFFF6B9D).withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color:
                  selected ? const Color(0xFFFF6B9D) : Colors.grey.shade300,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: selected
                  ? const Color(0xFFFF6B9D)
                  : const Color(0xFF74849A),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdoptionCard extends StatelessWidget {
  final AdoptionRequest request;
  final bool isShelter;

  const _AdoptionCard({
    required this.request,
    required this.isShelter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr =
        '${request.createdAt.day.toString().padLeft(2, '0')}/${request.createdAt.month.toString().padLeft(2, '0')}/${request.createdAt.year}';

    Color statusColor;
    String statusLabel;
    switch (request.status) {
      case 'approved':
        statusColor = Colors.green;
        statusLabel = 'Aprobada';
        break;
      case 'rejected':
        statusColor = Colors.redAccent;
        statusLabel = 'Rechazada';
        break;
      default:
        statusColor = Colors.orangeAccent;
        statusLabel = 'Pendiente';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: request.petImageUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        request.petImageUrl!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFFFE0B2),
                      ),
                      child: const Icon(Icons.pets, color: Colors.white),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          request.petName ?? 'Mascota ${request.petId.substring(0, 6)}',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          statusLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isShelter
                        ? 'Solicitante: ${request.adopterName ?? request.adopterId.substring(0, 6)}'
                        : 'Refugio: ${request.shelterName ?? request.shelterId.substring(0, 6)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Fecha: $dateStr',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (isShelter)
              PopupMenuButton<String>(
                onSelected: (value) {
                  context
                      .read<AdoptionsCubit>()
                      .changeStatus(request.id, value);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'approved', child: Text('Aprobar')),
                  PopupMenuItem(value: 'rejected', child: Text('Rechazar')),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
