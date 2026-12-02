import 'package:equatable/equatable.dart';

abstract class CustomerListEvent extends Equatable {
  const CustomerListEvent();
  @override
  List<Object?> get props => [];
}

/// Fired on first screen load and on pull-to-refresh — resets to page 1
/// (current search query ke saath).
class CustomerListRequested extends CustomerListEvent {
  const CustomerListRequested();
}

/// Fired when the user scrolls near the bottom — fetches the next page.
class CustomerListLoadMoreRequested extends CustomerListEvent {
  const CustomerListLoadMoreRequested();
}

/// Fired when the search text changes (already debounced in UI).
class CustomerListSearchChanged extends CustomerListEvent {
  const CustomerListSearchChanged(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}