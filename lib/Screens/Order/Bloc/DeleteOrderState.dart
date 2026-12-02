import 'package:equatable/equatable.dart';

enum DeleteOrderStatus { initial, loading, success, failure }

class DeleteOrderState extends Equatable {
  const DeleteOrderState({
    this.status = DeleteOrderStatus.initial,
    this.orderId,
    this.errorMessage,
  });

  final DeleteOrderStatus status;
  final int? orderId;
  final String? errorMessage;

  DeleteOrderState copyWith({
    DeleteOrderStatus? status,
    int? orderId,
    String? errorMessage,
  }) {
    return DeleteOrderState(
      status: status ?? this.status,
      orderId: orderId ?? this.orderId,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, orderId, errorMessage];
}