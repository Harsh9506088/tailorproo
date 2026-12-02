import 'package:equatable/equatable.dart';

abstract class OrderListEvent extends Equatable {
  const OrderListEvent();
  @override
  List<Object?> get props => [];
}

/// Fired on first load, pull-to-refresh, or whenever filters change.
/// Passing null for a filter means "no filter" — fetch everything.
class OrderListRequested extends OrderListEvent {
  const OrderListRequested({this.status, this.startDate, this.endDate});

  final String? status;
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  List<Object?> get props => [status, startDate, endDate];
}

class OrderListLoadMoreRequested extends OrderListEvent {
  const OrderListLoadMoreRequested();
}
class OrderRemovedLocally extends OrderListEvent {
  const OrderRemovedLocally(this.orderId);
  final int orderId;

  @override
  List<Object?> get props => [orderId];
}