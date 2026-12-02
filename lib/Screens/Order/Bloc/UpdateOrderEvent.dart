import 'package:equatable/equatable.dart';
import '../Data/Models/OrderModel.dart';

abstract class UpdateOrderEvent extends Equatable {
  const UpdateOrderEvent();
  @override
  List<Object?> get props => [];
}

class UpdateOrderSubmitted extends UpdateOrderEvent {
  const UpdateOrderSubmitted({required this.orderId, required this.request});
  final int orderId;
  final CreateOrderRequest request;

  @override
  List<Object?> get props => [orderId, request];
}
class UpdateQuickOrderSubmitted extends UpdateOrderEvent {
  const UpdateQuickOrderSubmitted({
    required this.orderId,
    required this.request,
  });
  final int orderId;
  final QuickOrderRequest request;

  @override
  List<Object?> get props => [orderId, request];
}