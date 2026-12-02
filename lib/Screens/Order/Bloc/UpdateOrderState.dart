import 'package:equatable/equatable.dart';
import '../Data/Models/OrderModel.dart';

enum UpdateOrderStatus { initial, loading, success, failure }

class UpdateOrderState extends Equatable {
  const UpdateOrderState({
    this.status = UpdateOrderStatus.initial,
    this.order,
    this.errorMessage,
  });

  final UpdateOrderStatus status;
  final OrderDetailModel? order;
  final String? errorMessage;

  UpdateOrderState copyWith({
    UpdateOrderStatus? status,
    OrderDetailModel? order,
    String? errorMessage,
  }) {
    return UpdateOrderState(
      status: status ?? this.status,
      order: order ?? this.order,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, order, errorMessage];
}