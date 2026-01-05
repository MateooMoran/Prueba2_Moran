import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/pet.dart';
import '../../domain/repositories/pets_repository.dart';
import '../../data/repositories/pets_repository_impl.dart';

part 'pets_state.dart';

class PetsCubit extends Cubit<PetsState> {
  PetsCubit({PetsRepository? repository})
      : _repository = repository ?? PetsRepositoryImpl(),
        super(PetsLoading());

  final PetsRepository _repository;

  Future<void> loadAvailablePets() async {
    emit(PetsLoading());
    try {
      final pets = await _repository.getAvailablePets();
      emit(PetsLoaded(pets));
    } catch (e) {
      emit(PetsError(e.toString()));
    }
  }
}
