part of 'shelters_map_cubit.dart';

abstract class SheltersMapState extends Equatable {
  const SheltersMapState();

  @override
  List<Object?> get props => [];
}

class SheltersMapLoading extends SheltersMapState {}

class SheltersMapLoaded extends SheltersMapState {
  final List<ShelterLocation> shelters;

  const SheltersMapLoaded(this.shelters);

  @override
  List<Object?> get props => [shelters];
}

class SheltersMapError extends SheltersMapState {
  final String message;

  const SheltersMapError(this.message);

  @override
  List<Object?> get props => [message];
}
