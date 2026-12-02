import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Network/api_exceptions.dart';
import '../Data/Repository/CustomerRepository.dart';
import 'DeleteCustomerEvent.dart';
import 'DeleteCustomerState.dart';


class DeleteCustomerBloc extends Bloc<DeleteCustomerEvent, DeleteCustomerState> {
  DeleteCustomerBloc(this._repository) : super(const DeleteCustomerState()) {
    on<DeleteCustomerRequested>(_onRequested);
  }

  final CustomerRepository _repository;

  Future<void> _onRequested(
      DeleteCustomerRequested event,
      Emitter<DeleteCustomerState> emit,
      ) async {
    emit(state.copyWith(status: DeleteCustomerStatus.loading));

    try {
      await _repository.deleteCustomer(event.customerId);
      emit(state.copyWith(status: DeleteCustomerStatus.success));
    } on ApiException catch (e) {
      emit(state.copyWith(status: DeleteCustomerStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: DeleteCustomerStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }
}