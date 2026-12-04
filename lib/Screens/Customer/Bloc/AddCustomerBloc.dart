import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Network/api_exceptions.dart';
import '../Data/Models/CustomerModel.dart';
import '../Data/Repository/CustomerRepository.dart';
import 'AddCustomerEvent.dart';
import 'AddCustomerState.dart';


class AddCustomerBloc extends Bloc<AddCustomerEvent, AddCustomerState> {
  AddCustomerBloc(this._repository) : super(const AddCustomerState()) {
    on<AddCustomerSubmitted>(_onSubmitted);
  }

  final CustomerRepository _repository;

  Future<void> _onSubmitted(
      AddCustomerSubmitted event,
      Emitter<AddCustomerState> emit,
      ) async {
    emit(state.copyWith(status: AddCustomerStatus.loading));

    try {
      final result = await _repository.addCustomer(
        AddCustomerRequest(
          name: event.name,
          mobileNumber: event.mobileNumber,
          email: event.email,
          address: event.address,
          city: event.city,
          state: event.state,
          pincode: event.pincode,
          notes: event.notes,
          image: event.image,
          whatsappOptIn: event.whatsappOptIn,
        ),
      );

      emit(state.copyWith(status: AddCustomerStatus.success, customer: result));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: AddCustomerStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: AddCustomerStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }
}