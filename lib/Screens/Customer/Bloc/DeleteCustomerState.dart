import 'package:equatable/equatable.dart';

enum DeleteCustomerStatus { initial, loading, success, failure }

class DeleteCustomerState extends Equatable {
  const DeleteCustomerState({
    this.status = DeleteCustomerStatus.initial,
    this.errorMessage,
  });

  final DeleteCustomerStatus status;
  final String? errorMessage;

  DeleteCustomerState copyWith({
    DeleteCustomerStatus? status,
    String? errorMessage,
  }) {
    return DeleteCustomerState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage];
}