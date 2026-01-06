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

      // Actualizar la lista en memoria para reflejar el nuevo estado
      final currentState = state;
      if (currentState is AdoptionsLoaded) {
        final updated = currentState.requests
            .map(
              (req) => req.id == requestId
                  ? AdoptionRequest(
                      id: req.id,
                      petId: req.petId,
                      adopterId: req.adopterId,
                      shelterId: req.shelterId,
                      status: status,
                      createdAt: req.createdAt,
                      petName: req.petName,
                      petImageUrl: req.petImageUrl,
                      shelterName: req.shelterName,
                      adopterName: req.adopterName,
                    )
                  : req,
            )
            .toList();
        emit(AdoptionsLoaded(updated));
      }
    } catch (_) {
      // se podría manejar mejor en UI
    }
  }
}
