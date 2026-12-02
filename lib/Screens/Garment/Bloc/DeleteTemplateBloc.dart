import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_exceptions.dart';
import '../Data/Repository/GarmentRepository.dart';
import 'DeleteTemplateEvent.dart';
import 'DeleteTemplateState.dart';

class DeleteTemplateBloc extends Bloc<DeleteTemplateEvent, DeleteTemplateState> {
  DeleteTemplateBloc(this._repository) : super(const DeleteTemplateState()) {
    on<DeleteTemplateSubmitted>(_onSubmitted);
    on<DeleteTemplateReset>((event, emit) => emit(const DeleteTemplateState()));
  }

  final GarmentRepository _repository;

  Future<void> _onSubmitted(
      DeleteTemplateSubmitted event,
      Emitter<DeleteTemplateState> emit,
      ) async {
    emit(state.copyWith(
      status: DeleteTemplateStatus.loading,
      templateId: event.templateId,
      garmentTypeId: event.garmentTypeId,
    ));

    try {
      await _repository.deleteTemplate(event.templateId);
      emit(state.copyWith(
        status: DeleteTemplateStatus.success,
        templateId: event.templateId,
        garmentTypeId: event.garmentTypeId,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: DeleteTemplateStatus.failure,
        errorMessage: e.message,
        templateId: event.templateId,
        garmentTypeId: event.garmentTypeId,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: DeleteTemplateStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
        templateId: event.templateId,
        garmentTypeId: event.garmentTypeId,
      ));
    }
  }
}