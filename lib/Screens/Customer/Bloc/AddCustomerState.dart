import 'package:equatable/equatable.dart';
import '../Data/Models/CustomerModel.dart';

enum AddCustomerStatus { initial, loading, success, failure }

class AddCustomerState extends Equatable {
  const AddCustomerState({
    this.status = AddCustomerStatus.initial,
    this.customer,
    this.errorMessage,
  });

  final AddCustomerStatus status;
  final CustomerModel? customer;
  final String? errorMessage;

  AddCustomerState copyWith({
    AddCustomerStatus? status,
    CustomerModel? customer,
    String? errorMessage,
  }) {
    return AddCustomerState(
      status: status ?? this.status,
      customer: customer ?? this.customer,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, customer, errorMessage];
}