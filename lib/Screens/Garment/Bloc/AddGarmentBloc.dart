import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_exceptions.dart';
import '../Data/Models/GarmentModel.dart';
import '../Data/Repository/GarmentRepository.dart';
import 'AddGarmentEvent.dart';
import 'AddGarmentState.dart';


class AddGarmentBloc extends Bloc<AddGarmentEvent, AddGarmentState> {
  AddGarmentBloc(this._repository) : super(const AddGarmentState()) {
    on<AddGarmentSubmitted>(_onSubmitted);
  }

  final GarmentRepository _repository;

  Future<void> _onSubmitted(
      AddGarmentSubmitted event,
      Emitter<AddGarmentState> emit,
      ) async {
    emit(state.copyWith(status: AddGarmentStatus.loading));

    try {
      final result = await _repository.createGarment(
        CreateGarmentRequest(
          name: event.name,
          description: event.description,
          category: event.category,
        ),
      );

      emit(state.copyWith(status: AddGarmentStatus.success, garment: result));
    } on ApiException catch (e) {
      emit(state.copyWith(status: AddGarmentStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: AddGarmentStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }
}