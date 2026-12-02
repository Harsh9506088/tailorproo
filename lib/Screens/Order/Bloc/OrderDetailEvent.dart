import 'package:equatable/equatable.dart';

abstract class OrderDetailEvent extends Equatable {
  const OrderDetailEvent();
  @override
  List<Object?> get props => [];
}

class OrderDetailRequested extends OrderDetailEvent {
  const OrderDetailRequested(this.orderId);
  final int orderId;

  @override
  List<Object?> get props => [orderId];
}
class OrderStatusChangeRequested extends OrderDetailEvent {
  const OrderStatusChangeRequested(this.orderId, this.status, {this.amount});
  final int orderId;
  final String status;
  final double? amount;

  @override
  List<Object?> get props => [orderId, status, amount];
}