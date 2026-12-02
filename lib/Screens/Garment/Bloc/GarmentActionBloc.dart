import 'package:flutter_bloc/flutter_bloc.dart';
import '../Data/Repository/GarmentRepository.dart';
import '../Data/Models/GarmentModel.dart';
import 'GarmentActionEvent.dart';
import 'GarmentActionState.dart';

class GarmentActionBloc extends Bloc<GarmentActionEvent, GarmentActionState> {
  GarmentActionBloc(this._repository) : super(const GarmentActionState()) {
    on<GarmentEditSubmitted>(_onEditSubmitted);
    on<GarmentDeleteSubmitted>(_onDeleteSubmitted);
    on<GarmentActionReset>((event, emit) => emit(const GarmentActionState()));
  }

  final GarmentRepository _repository;

  Future<void> _onEditSubmitted(
      GarmentEditSubmitted event,
      Emitter<GarmentActionState> emit,
      ) async {
    emit(state.copyWith(
      status: GarmentActionStatus.loading,
      type: GarmentActionType.edit,
      targetId: event.id,
    ));
    try {
      final updated = await _repository.updateGarment(
        event.id,
        UpdateGarmentRequest(
          name: event.name,
          description: event.description,
          category: event.category,
        ),
      );
      emit(state.copyWith(
        status: GarmentActionStatus.success,
        type: GarmentActionType.edit,
        targetId: event.id,
        updatedGarment: updated,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: GarmentActionStatus.failure,
        type: GarmentActionType.edit,
        targetId: event.id,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteSubmitted(
      GarmentDeleteSubmitted event,
      Emitter<GarmentActionState> emit,
      ) async {
    emit(state.copyWith(
      status: GarmentActionStatus.loading,
      type: GarmentActionType.delete,
      targetId: event.id,
    ));
    try {
      await _repository.deleteGarment(event.id);
      emit(state.copyWith(
        status: GarmentActionStatus.success,
        type: GarmentActionType.delete,
        targetId: event.id,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: GarmentActionStatus.failure,
        type: GarmentActionType.delete,
        targetId: event.id,
        errorMessage: e.toString(),
      ));
    }
  }
}