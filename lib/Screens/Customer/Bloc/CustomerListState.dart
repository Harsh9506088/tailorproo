import 'package:equatable/equatable.dart';

import '../Data/Models/CustomerModel.dart';

enum CustomerListStatus { initial, loading, loadingMore, success, failure }

class CustomerListState extends Equatable {
  const CustomerListState({
    this.status = CustomerListStatus.initial,
    this.customers = const [],
    this.currentPage = 1,
    this.limit = 10,
    this.hasNextPage = true,
    this.totalCount = 0,
    this.searchQuery = '',
    this.errorMessage,
  });

  final CustomerListStatus status;
  final List<CustomerModel> customers;
  final int currentPage;
  final int limit;
  final bool hasNextPage;
  final int totalCount;
  final String searchQuery;
  final String? errorMessage;

  /// Name ya mobile number se local filter.
  List<CustomerModel> get filteredCustomers {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return customers;
    return customers.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.mobileNumber.contains(q);
    }).toList();
  }

  CustomerListState copyWith({
    CustomerListStatus? status,
    List<CustomerModel>? customers,
    int? currentPage,
    int? limit,
    bool? hasNextPage,
    int? totalCount,
    String? searchQuery,
    String? errorMessage,
  }) {
    return CustomerListState(
      status: status ?? this.status,
      customers: customers ?? this.customers,
      currentPage: currentPage ?? this.currentPage,
      limit: limit ?? this.limit,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      totalCount: totalCount ?? this.totalCount,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    customers,
    currentPage,
    limit,
    hasNextPage,
    totalCount,
    searchQuery,
    errorMessage,
  ];
}