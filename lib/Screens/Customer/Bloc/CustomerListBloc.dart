import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_exceptions.dart';
import '../Data/Repository/CustomerRepository.dart';
import 'CustomerListEvent.dart';
import 'CustomerListState.dart';

class CustomerListBloc extends Bloc<CustomerListEvent, CustomerListState> {
  CustomerListBloc(this._repository) : super(const CustomerListState()) {
    on<CustomerListRequested>(_onRequested);
    on<CustomerListLoadMoreRequested>(_onLoadMoreRequested);
    on<CustomerListSearchChanged>(_onSearchChanged);
  }

  final CustomerRepository _repository;
  static const int _pageLimit = 10;

  Future<void> _onRequested(
      CustomerListRequested event,
      Emitter<CustomerListState> emit,
      ) async {
    emit(state.copyWith(status: CustomerListStatus.loading));

    try {
      final result = await _repository.getCustomers(page: 1, limit: _pageLimit);

      emit(state.copyWith(
        status: CustomerListStatus.success,
        customers: result.customers,
        currentPage: result.pagination.page,
        limit: result.pagination.limit,
        hasNextPage: result.pagination.hasNextPage,
        totalCount: result.pagination.total,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
          status: CustomerListStatus.failure, errorMessage: e.message));
      return;
    } catch (_) {
      emit(state.copyWith(
        status: CustomerListStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
      return;
    }

    // Refresh ke baad bhi search active ho to baaki pages load karo.
    if (state.searchQuery.isNotEmpty) await _loadAllRemaining(emit);
  }

  Future<void> _onSearchChanged(
      CustomerListSearchChanged event,
      Emitter<CustomerListState> emit,
      ) async {
    final query = event.query.trim();
    emit(state.copyWith(searchQuery: query));

    if (query.isNotEmpty) await _loadAllRemaining(emit);
  }

  /// Search ke liye: jab tak pages bache hain, sab fetch karo.
  Future<void> _loadAllRemaining(Emitter<CustomerListState> emit) async {
    if (state.status == CustomerListStatus.loading ||
        state.status == CustomerListStatus.loadingMore) return;
    if (!state.hasNextPage) return;

    emit(state.copyWith(status: CustomerListStatus.loadingMore));

    try {
      while (state.hasNextPage && state.searchQuery.isNotEmpty) {
        final result = await _repository.getCustomers(
          page: state.currentPage + 1,
          limit: state.limit,
        );

        emit(state.copyWith(
          status: CustomerListStatus.loadingMore,
          customers: [...state.customers, ...result.customers],
          currentPage: result.pagination.page,
          hasNextPage: result.pagination.hasNextPage,
          totalCount: result.pagination.total,
        ));
      }
      emit(state.copyWith(status: CustomerListStatus.success));
    } on ApiException catch (e) {
      emit(state.copyWith(
          status: CustomerListStatus.success, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: CustomerListStatus.success,
        errorMessage: 'Failed to load more customers.',
      ));
    }
  }

  Future<void> _onLoadMoreRequested(
      CustomerListLoadMoreRequested event,
      Emitter<CustomerListState> emit,
      ) async {
    if (state.status == CustomerListStatus.loadingMore ||
        state.status == CustomerListStatus.loading) return;
    if (!state.hasNextPage) return;

    emit(state.copyWith(status: CustomerListStatus.loadingMore));

    try {
      final result = await _repository.getCustomers(
        page: state.currentPage + 1,
        limit: state.limit,
      );

      emit(state.copyWith(
        status: CustomerListStatus.success,
        customers: [...state.customers, ...result.customers],
        currentPage: result.pagination.page,
        hasNextPage: result.pagination.hasNextPage,
        totalCount: result.pagination.total,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
          status: CustomerListStatus.success, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: CustomerListStatus.success,
        errorMessage: 'Failed to load more customers.',
      ));
    }
  }
}