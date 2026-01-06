import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/pet.dart';
import '../../domain/repositories/pets_repository.dart';
import '../../data/repositories/pets_repository_impl.dart';
import 'package:prueba2_petadopt/core/services/favorites_service.dart';

part 'pets_state.dart';

class PetsCubit extends Cubit<PetsState> {
  PetsCubit({PetsRepository? repository})
      : _repository = repository ?? PetsRepositoryImpl(),
        super(PetsLoading());

  final PetsRepository _repository;
  List<Pet> _allPets = [];
  String _searchQuery = '';
  String? _speciesFilter;
  String _sortBy = 'name'; // name | age
  String? _userId;
  Set<String> _favoritePetIds = {};
  bool _onlyFavorites = false;

  Future<void> loadAvailablePets({String? userId}) async {
    emit(PetsLoading());
    try {
      _userId = userId;
      _allPets = await _repository.getAvailablePets();
      if (_userId != null) {
        await _loadFavorites();
      }
      _applyFilters();
    } catch (e) {
      emit(PetsError(e.toString()));
    }
  }

  void search(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
  }

  void filterBySpecies(String? species) {
    _speciesFilter = species;
    _applyFilters();
  }

  void sortBy(String sortField) {
    _sortBy = sortField;
    _applyFilters();
  }

  Future<void> setOnlyFavorites(bool value) async {
    _onlyFavorites = value;
    if (_onlyFavorites && _userId != null) {
      await _loadFavorites();
    }
    _applyFilters();
  }

  Future<void> _loadFavorites() async {
    if (_userId == null) return;
    try {
      final ids = await FavoritesService.getFavoritePetIds(userId: _userId!);
      _favoritePetIds = ids.toSet();
    } catch (_) {
      // si falla, simplemente no se aplicará filtro por favoritos
    }
  }

  void _applyFilters() {
    var filtered = List<Pet>.from(_allPets);

    // Filtro por búsqueda
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((pet) {
        return pet.name.toLowerCase().contains(_searchQuery) ||
            pet.species.toLowerCase().contains(_searchQuery) ||
            (pet.breed?.toLowerCase().contains(_searchQuery) ?? false);
      }).toList();
    }

    // Filtro por especie
    if (_speciesFilter != null && _speciesFilter!.isNotEmpty) {
      filtered = filtered.where((pet) => pet.species.toLowerCase() == _speciesFilter!.toLowerCase()).toList();
    }

    // Filtro por favoritos
    if (_onlyFavorites && _favoritePetIds.isNotEmpty) {
      filtered = filtered.where((pet) => _favoritePetIds.contains(pet.id)).toList();
    }

    // Ordenamiento
    if (_sortBy == 'name') {
      filtered.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortBy == 'age') {
      filtered.sort((a, b) => (a.age ?? 0).compareTo(b.age ?? 0));
    }

    emit(PetsLoaded(
      filtered,
      searchQuery: _searchQuery,
      speciesFilter: _speciesFilter,
      sortBy: _sortBy,
      onlyFavorites: _onlyFavorites,
    ));
  }
}
