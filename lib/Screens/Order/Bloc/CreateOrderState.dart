import 'package:equatable/equatable.dart';
import '../Data/Models/OrderModel.dart';

enum CreateOrderStatus { initial, loading, success, failure }

class CreateOrderState extends Equatable {
  const CreateOrderState({
    this.status = CreateOrderStatus.initial,
    this.order,
    this.errorMessage,
  });

  final CreateOrderStatus status;
  final OrderModel? order;
  final String? errorMessage;

  CreateOrderState copyWith({
    CreateOrderStatus? status,
    OrderModel? order,
    String? errorMessage,
  }) {
    return CreateOrderState(
      status: status ?? this.status,
      order: order ?? this.order,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, order, errorMessage];
}