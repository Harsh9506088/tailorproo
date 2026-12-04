import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Network/api_exceptions.dart';
import '../Data/Models/CustomerModel.dart';
import '../Data/Repository/CustomerRepository.dart';
import 'EditCustomerEvent.dart';
import 'EditCustomerState.dart';


class EditCustomerBloc extends Bloc<EditCustomerEvent, EditCustomerState> {
  EditCustomerBloc(this._repository) : super(const EditCustomerState()) {
    on<EditCustomerSubmitted>(_onSubmitted);
  }

  final CustomerRepository _repository;

  Future<void> _onSubmitted(
      EditCustomerSubmitted event,
      Emitter<EditCustomerState> emit,
      ) async {
    emit(state.copyWith(status: EditCustomerStatus.loading));

    try {
      final result = await _repository.updateCustomer(
        event.customerId,
        UpdateCustomerRequest(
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
          removeImage: event.removeImage,
        ),
      );

      emit(state.copyWith(status: EditCustomerStatus.success, customer: result));
    } on ApiException catch (e) {
      emit(state.copyWith(status: EditCustomerStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: EditCustomerStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }
}