import 'package:equatable/equatable.dart';

abstract class DeleteCustomerEvent extends Equatable {
  const DeleteCustomerEvent();
  @override
  List<Object?> get props => [];
}

class DeleteCustomerRequested extends DeleteCustomerEvent {
  const DeleteCustomerRequested(this.customerId);
  final int customerId;

  @override
  List<Object?> get props => [customerId];
}