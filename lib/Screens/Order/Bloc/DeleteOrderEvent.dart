import 'package:equatable/equatable.dart';

abstract class DeleteOrderEvent extends Equatable {
  const DeleteOrderEvent();
  @override
  List<Object?> get props => [];
}

class DeleteOrderSubmitted extends DeleteOrderEvent {
  const DeleteOrderSubmitted(this.orderId);
  final int orderId;

  @override
  List<Object?> get props => [orderId];
}