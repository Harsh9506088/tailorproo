import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Network/api_exceptions.dart';
import '../Data/Repository/OrderRepository.dart';
import 'OrderDetailEvent.dart';
import 'OrderDetailState.dart';

class OrderDetailBloc extends Bloc<OrderDetailEvent, OrderDetailState> {
  OrderDetailBloc(this._repository) : super(const OrderDetailState()) {
    on<OrderDetailRequested>(_onRequested);
    on<OrderStatusChangeRequested>(_onStatusChangeRequested);
  }

  final OrderRepository _repository;

  Future<void> _onRequested(
    OrderDetailRequested event,
    Emitter<OrderDetailState> emit,
  ) async {
    emit(state.copyWith(status: OrderDetailStatus.loading));
    try {
      final result = await _repository.getOrderById(event.orderId);
      emit(state.copyWith(status: OrderDetailStatus.success, order: result));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: OrderDetailStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: OrderDetailStatus.failure,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  Future<void> _onStatusChangeRequested(
    OrderStatusChangeRequested event,
    Emitter<OrderDetailState> emit,
  ) async {
    emit(state.copyWith(isUpdatingStatus: true, errorMessage: null));
    try {
      final updated = await _repository.updateOrderStatus(
        event.orderId,
        event.status,
        amount: event.amount,
      );
      emit(state.copyWith(order: updated, isUpdatingStatus: false));
    } on ApiException catch (e) {
      emit(state.copyWith(isUpdatingStatus: false, errorMessage: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          isUpdatingStatus: false,
          errorMessage: 'Failed to update status. Please try again.',
        ),
      );
    }
  }
}
