import 'package:equatable/equatable.dart';

abstract class CustomerDetailEvent extends Equatable {
  const CustomerDetailEvent();
  @override
  List<Object?> get props => [];
}

class CustomerDetailRequested extends CustomerDetailEvent {
  const CustomerDetailRequested(this.customerId);
  final int customerId;

  @override
  List<Object?> get props => [customerId];
}