part of 'pets_cubit.dart';

abstract class PetsState extends Equatable {
  const PetsState();

  @override
  List<Object?> get props => [];
}

class PetsLoading extends PetsState {}

class PetsLoaded extends PetsState {
  final List<Pet> pets;

  const PetsLoaded(this.pets);

  @override
  List<Object?> get props => [pets];
}

class PetsError extends PetsState {
  final String message;

  const PetsError(this.message);

  @override
  List<Object?> get props => [message];
}
