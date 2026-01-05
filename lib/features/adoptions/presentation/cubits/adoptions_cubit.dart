import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/adoption_request.dart';
import '../../domain/repositories/adoptions_repository.dart';
import '../../data/repositories/adoptions_repository_impl.dart';

part 'adoptions_state.dart';

class AdoptionsCubit extends Cubit<AdoptionsState> {
  AdoptionsCubit({AdoptionsRepository? repository})
      : _repository = repository ?? AdoptionsRepositoryImpl(),
        super(AdoptionsLoading());

  final AdoptionsRepository _repository;

  Future<void> loadForAdopter(String adopterId) async {
    emit(AdoptionsLoading());
    try {
      final list = await _repository.getRequestsForAdopter(adopterId);
      emit(AdoptionsLoaded(list));
    } catch (e) {
      emit(AdoptionsError(e.toString()));
    }
  }

  Future<void> loadForShelter(String shelterId) async {
    emit(AdoptionsLoading());
    try {
      final list = await _repository.getRequestsForShelter(shelterId);
      emit(AdoptionsLoaded(list));
    } catch (e) {
      emit(AdoptionsError(e.toString()));
    }
  }

  Future<void> changeStatus(String requestId, String status) async {
    try {
      await _repository.updateStatus(requestId: requestId, status: status);
    } catch (_) {
      // se podría manejar mejor en UI
    }
  }
}
