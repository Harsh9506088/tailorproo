import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Network/api_exceptions.dart';

import '../Data/Models/TemplateModel.dart';
import '../Data/Repository/GarmentRepository.dart';
import 'AddTemplateEvent.dart';
import 'AddTemplateState.dart';


class AddTemplateBloc extends Bloc<AddTemplateEvent, AddTemplateState> {
  AddTemplateBloc(this._repository) : super(const AddTemplateState()) {
    on<AddTemplateSubmitted>(_onSubmitted);
    on<AddTemplateReset>((event, emit) => emit(const AddTemplateState()));
  }

  final GarmentRepository _repository;

  Future<void> _onSubmitted(
      AddTemplateSubmitted event,
      Emitter<AddTemplateState> emit,
      ) async {
    emit(state.copyWith(
      status: AddTemplateStatus.loading,
      targetGarmentId: event.garmentTypeId,
    ));

    try {
      final result = await _repository.createTemplate(
        CreateTemplateRequest(
          garmentTypeId: event.garmentTypeId,
          name: event.name,
          description: event.description,
          gender: event.gender,
          fields: event.fields,
        ),
      );

      emit(state.copyWith(
        status: AddTemplateStatus.success,
        template: result,
        targetGarmentId: event.garmentTypeId,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: AddTemplateStatus.failure,
        errorMessage: e.message,
        targetGarmentId: event.garmentTypeId,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: AddTemplateStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
        targetGarmentId: event.garmentTypeId,
      ));
    }
  }




}

class AddTemplateReset extends AddTemplateEvent {
  const AddTemplateReset();
}