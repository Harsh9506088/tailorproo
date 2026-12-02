import 'package:equatable/equatable.dart';
import '../Data/Models/CustomerModel.dart';

enum EditCustomerStatus { initial, loading, success, failure }

class EditCustomerState extends Equatable {
  const EditCustomerState({
    this.status = EditCustomerStatus.initial,
    this.customer,
    this.errorMessage,
  });

  final EditCustomerStatus status;
  final CustomerModel? customer;
  final String? errorMessage;

  EditCustomerState copyWith({
    EditCustomerStatus? status,
    CustomerModel? customer,
    String? errorMessage,
  }) {
    return EditCustomerState(
      status: status ?? this.status,
      customer: customer ?? this.customer,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, customer, errorMessage];
}