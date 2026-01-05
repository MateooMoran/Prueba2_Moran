import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/shelter_location.dart';
import '../../domain/repositories/shelters_repository.dart';
import '../../data/repositories/shelters_repository_impl.dart';

part 'shelters_map_state.dart';

class SheltersMapCubit extends Cubit<SheltersMapState> {
  SheltersMapCubit({SheltersRepository? repository})
      : _repository = repository ?? SheltersRepositoryImpl(),
        super(SheltersMapLoading());

  final SheltersRepository _repository;

  Future<void> loadShelters() async {
    emit(SheltersMapLoading());
    try {
      final shelters = await _repository.getShelters();
      emit(SheltersMapLoaded(shelters));
    } catch (e) {
      emit(SheltersMapError(e.toString()));
    }
  }
}
