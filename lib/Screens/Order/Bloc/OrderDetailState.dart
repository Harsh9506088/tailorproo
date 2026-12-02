import 'package:equatable/equatable.dart';
import '../Data/Models/OrderModel.dart';

enum OrderDetailStatus { initial, loading, success, failure }

class OrderDetailState extends Equatable {
  const OrderDetailState({
    this.status = OrderDetailStatus.initial,
    this.order,
    this.errorMessage,
    this.isUpdatingStatus = false,
  });

  final OrderDetailStatus status;
  final OrderDetailModel? order;
  final String? errorMessage;
  final bool isUpdatingStatus;

  OrderDetailState copyWith({
    OrderDetailStatus? status,
    OrderDetailModel? order,
    String? errorMessage,
    bool? isUpdatingStatus,
  }) {
    return OrderDetailState(
      status: status ?? this.status,
      order: order ?? this.order,
      errorMessage: errorMessage,
      isUpdatingStatus: isUpdatingStatus ?? this.isUpdatingStatus,
    );
  }

  @override
  List<Object?> get props => [status, order, errorMessage, isUpdatingStatus];
}