import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_exceptions.dart';
import '../Data/Repository/OrderRepository.dart';
import 'UpdateOrderEvent.dart';
import 'UpdateOrderState.dart';


class UpdateOrderBloc extends Bloc<UpdateOrderEvent, UpdateOrderState> {
  UpdateOrderBloc(this._repository) : super(const UpdateOrderState()) {
    on<UpdateOrderSubmitted>(_onSubmitted);
    on<UpdateQuickOrderSubmitted>(_onQuickSubmitted);
  }

  final OrderRepository _repository;

  Future<void> _onSubmitted(
      UpdateOrderSubmitted event,
      Emitter<UpdateOrderState> emit,
      ) async {
    emit(state.copyWith(status: UpdateOrderStatus.loading));
    try {
      final result = await _repository.updateOrder(event.orderId, event.request);
      emit(state.copyWith(status: UpdateOrderStatus.success, order: result));
    } on ApiException catch (e) {
      emit(state.copyWith(status: UpdateOrderStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: UpdateOrderStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }
  Future<void> _onQuickSubmitted(
      UpdateQuickOrderSubmitted event,
      Emitter<UpdateOrderState> emit,
      ) async {
    emit(state.copyWith(status: UpdateOrderStatus.loading));
    try {
      final result =
      await _repository.updateQuickOrder(event.orderId, event.request);
      emit(state.copyWith(status: UpdateOrderStatus.success, order: result));
    } on ApiException catch (e) {
      emit(state.copyWith(
          status: UpdateOrderStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: UpdateOrderStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }
}