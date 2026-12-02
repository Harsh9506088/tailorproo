import 'package:equatable/equatable.dart';
import '../Data/Models/OrderModel.dart';

enum OrderListStatus { initial, loading, loadingMore, success, failure }

class OrderListState extends Equatable {
  const OrderListState({
    this.status = OrderListStatus.initial,
    this.orders = const [],
    this.currentPage = 1,
    this.limit = 10,
    this.hasNextPage = true,
    this.totalCount = 0,
    this.statusFilter,
    this.startDate,
    this.endDate,
    this.errorMessage,
  });

  final OrderListStatus status;
  final List<OrderSummary> orders;
  final int currentPage;
  final int limit;
  final bool hasNextPage;
  final int totalCount;
  final String? statusFilter;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? errorMessage;

  OrderListState copyWith({
    OrderListStatus? status,
    List<OrderSummary>? orders,
    int? currentPage,
    int? limit,
    bool? hasNextPage,
    int? totalCount,
    String? statusFilter,
    bool clearStatusFilter = false,
    DateTime? startDate,
    DateTime? endDate,
    bool clearDateRange = false,
    String? errorMessage,
  }) {
    return OrderListState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      currentPage: currentPage ?? this.currentPage,
      limit: limit ?? this.limit,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      totalCount: totalCount ?? this.totalCount,
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      startDate: clearDateRange ? null : (startDate ?? this.startDate),
      endDate: clearDateRange ? null : (endDate ?? this.endDate),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    orders,
    currentPage,
    limit,
    hasNextPage,
    totalCount,
    statusFilter,
    startDate,
    endDate,
    errorMessage,
  ];
}