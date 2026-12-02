import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Network/api_exceptions.dart';
import '../Data/Repository/CustomerRepository.dart';
import 'CustomerDetailEvent.dart';
import 'CustomerDetailState.dart';

class CustomerDetailBloc extends Bloc<CustomerDetailEvent, CustomerDetailState> {
  CustomerDetailBloc(this._repository) : super(const CustomerDetailState()) {
    on<CustomerDetailRequested>(_onRequested);
  }

  final CustomerRepository _repository;

  Future<void> _onRequested(
      CustomerDetailRequested event,
      Emitter<CustomerDetailState> emit,
      ) async {
    emit(state.copyWith(status: CustomerDetailStatus.loading));
    try {
      final result = await _repository.getCustomerById(event.customerId);
      emit(state.copyWith(status: CustomerDetailStatus.success, customer: result));
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerDetailStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: CustomerDetailStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }
}