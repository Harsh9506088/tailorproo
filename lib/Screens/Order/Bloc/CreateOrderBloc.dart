import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_exceptions.dart';
import '../Data/Repository/OrderRepository.dart';
import 'CreateOrderEvent.dart';
import 'CreateOrderState.dart';


class CreateOrderBloc extends Bloc<CreateOrderEvent, CreateOrderState> {
  CreateOrderBloc(this._repository) : super(const CreateOrderState()) {
    on<CreateOrderSubmitted>(_onSubmitted);
    on<CreateQuickOrderSubmitted>(_onQuickSubmitted);
  }

  final OrderRepository _repository;

  Future<void> _onSubmitted(
      CreateOrderSubmitted event,
      Emitter<CreateOrderState> emit,
      ) async {
    emit(state.copyWith(status: CreateOrderStatus.loading));

    try {
      final result = await _repository.createOrder(event.request);
      emit(state.copyWith(status: CreateOrderStatus.success, order: result));
    } on ApiException catch (e) {
      emit(state.copyWith(status: CreateOrderStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: CreateOrderStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }
  Future<void> _onQuickSubmitted(
      CreateQuickOrderSubmitted event,
      Emitter<CreateOrderState> emit,
      ) async {
    emit(state.copyWith(status: CreateOrderStatus.loading));

    try {
      final result = await _repository.createQuickOrder(event.request);
      emit(state.copyWith(status: CreateOrderStatus.success, order: result));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: CreateOrderStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: CreateOrderStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }
}