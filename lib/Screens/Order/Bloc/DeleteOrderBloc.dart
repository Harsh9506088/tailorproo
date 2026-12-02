import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Network/api_exceptions.dart';
import '../Data/Repository/OrderRepository.dart';
import 'DeleteOrderEvent.dart';
import 'DeleteOrderState.dart';

class DeleteOrderBloc extends Bloc<DeleteOrderEvent, DeleteOrderState> {
  DeleteOrderBloc(this._repository) : super(const DeleteOrderState()) {
    on<DeleteOrderSubmitted>(_onSubmitted);
  }

  final OrderRepository _repository;

  Future<void> _onSubmitted(
      DeleteOrderSubmitted event,
      Emitter<DeleteOrderState> emit,
      ) async {
    emit(state.copyWith(status: DeleteOrderStatus.loading, orderId: event.orderId));

    try {
      await _repository.deleteOrder(event.orderId);
      emit(state.copyWith(status: DeleteOrderStatus.success, orderId: event.orderId));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: DeleteOrderStatus.failure,
        errorMessage: e.message,
        orderId: event.orderId,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: DeleteOrderStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
        orderId: event.orderId,
      ));
    }
  }
}