part of 'adoptions_cubit.dart';

abstract class AdoptionsState extends Equatable {
  const AdoptionsState();

  @override
  List<Object?> get props => [];
}

class AdoptionsLoading extends AdoptionsState {}

class AdoptionsLoaded extends AdoptionsState {
  final List<AdoptionRequest> requests;

  const AdoptionsLoaded(this.requests);

  @override
  List<Object?> get props => [requests];
}

class AdoptionsError extends AdoptionsState {
  final String message;

  const AdoptionsError(this.message);

  @override
  List<Object?> get props => [message];
}
