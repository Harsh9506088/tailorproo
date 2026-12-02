import 'package:equatable/equatable.dart';
import '../Data/Models/OrderModel.dart';

abstract class CreateOrderEvent extends Equatable {
  const CreateOrderEvent();
  @override
  List<Object?> get props => [];
}

class CreateOrderSubmitted extends CreateOrderEvent {
  const CreateOrderSubmitted(this.request);
  final CreateOrderRequest request;

  @override
  List<Object?> get props => [request];
}
class CreateQuickOrderSubmitted extends CreateOrderEvent {
  const CreateQuickOrderSubmitted(this.request);
  final QuickOrderRequest request;

  @override
  List<Object?> get props => [request];
}