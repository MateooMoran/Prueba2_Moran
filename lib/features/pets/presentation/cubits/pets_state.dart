part of 'pets_cubit.dart';

abstract class PetsState extends Equatable {
  const PetsState();

  @override
  List<Object?> get props => [];
}

class PetsLoading extends PetsState {}

class PetsLoaded extends PetsState {
  final List<Pet> pets;
  final String? searchQuery;
  final String? speciesFilter;
  final String? sortBy;
   final bool onlyFavorites;

  const PetsLoaded(
    this.pets, {
    this.searchQuery,
    this.speciesFilter,
    this.sortBy,
    this.onlyFavorites = false,
  });

  @override
  List<Object?> get props => [pets, searchQuery, speciesFilter, sortBy, onlyFavorites];
}

class PetsError extends PetsState {
  final String message;

  const PetsError(this.message);

  @override
  List<Object?> get props => [message];
}
