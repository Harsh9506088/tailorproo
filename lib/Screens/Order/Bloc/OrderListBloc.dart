import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Core/Network/api_exceptions.dart';
import '../Data/Repository/OrderRepository.dart';
import 'OrderListEvent.dart';
import 'OrderListState.dart';


class OrderListBloc extends Bloc<OrderListEvent, OrderListState> {
  OrderListBloc(this._repository) : super(const OrderListState()) {
    on<OrderListRequested>(_onRequested);
    on<OrderListLoadMoreRequested>(_onLoadMoreRequested);
    on<OrderRemovedLocally>(_onRemovedLocally);
  }

  final OrderRepository _repository;
  static const int _pageLimit = 10;

  Future<void> _onRequested(
      OrderListRequested event,
      Emitter<OrderListState> emit,
      ) async {
    emit(state.copyWith(
      status: OrderListStatus.loading,
      statusFilter: event.status,
      clearStatusFilter: event.status == null,
      startDate: event.startDate,
      endDate: event.endDate,
      clearDateRange: event.startDate == null && event.endDate == null,
    ));

    try {
      final result = await _repository.getOrders(
        page: 1,
        limit: _pageLimit,
        status: event.status,
        startDate: event.startDate,
        endDate: event.endDate,
      );

      emit(state.copyWith(
        status: OrderListStatus.success,
        orders: result.orders,
        currentPage: result.pagination.page,
        limit: result.pagination.limit,
        hasNextPage: result.pagination.hasNextPage,
        totalCount: result.pagination.total,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(status: OrderListStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: OrderListStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }

  Future<void> _onLoadMoreRequested(
      OrderListLoadMoreRequested event,
      Emitter<OrderListState> emit,
      ) async {
    if (state.status == OrderListStatus.loadingMore) return;
    if (!state.hasNextPage) return;

    emit(state.copyWith(status: OrderListStatus.loadingMore));

    try {
      final nextPage = state.currentPage + 1;
      final result = await _repository.getOrders(
        page: nextPage,
        limit: state.limit,
        status: state.statusFilter,
        startDate: state.startDate,
        endDate: state.endDate,
      );

      emit(state.copyWith(
        status: OrderListStatus.success,
        orders: [...state.orders, ...result.orders],
        currentPage: result.pagination.page,
        hasNextPage: result.pagination.hasNextPage,
        totalCount: result.pagination.total,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(status: OrderListStatus.success, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: OrderListStatus.success,
        errorMessage: 'Failed to load more orders.',
      ));
    }
  }
  void _onRemovedLocally(
      OrderRemovedLocally event,
      Emitter<OrderListState> emit,
      ) {
    emit(state.copyWith(
      orders: state.orders.where((o) => o.id != event.orderId).toList(),
      totalCount: state.totalCount > 0 ? state.totalCount - 1 : 0,
    ));
  }
}