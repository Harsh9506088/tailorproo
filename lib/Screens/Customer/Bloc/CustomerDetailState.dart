import 'package:equatable/equatable.dart';
import '../Data/Models/CustomerModel.dart';

enum CustomerDetailStatus { initial, loading, success, failure }

class CustomerDetailState extends Equatable {
  const CustomerDetailState({
    this.status = CustomerDetailStatus.initial,
    this.customer,
    this.errorMessage,
  });

  final CustomerDetailStatus status;
  final CustomerDetailModel? customer;
  final String? errorMessage;

  CustomerDetailState copyWith({
    CustomerDetailStatus? status,
    CustomerDetailModel? customer,
    String? errorMessage,
  }) {
    return CustomerDetailState(
      status: status ?? this.status,
      customer: customer ?? this.customer,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, customer, errorMessage];
}