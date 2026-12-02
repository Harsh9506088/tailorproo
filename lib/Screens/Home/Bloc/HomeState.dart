import 'package:equatable/equatable.dart';

import '../Data/Models/HomeModel.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

/// First load, nothing on screen yet — HomeScreen shows a skeleton.
class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final HomeStats stats;
  final bool isRefreshing;

  const HomeLoaded(this.stats, {this.isRefreshing = false});

  HomeLoaded copyWith({HomeStats? stats, bool? isRefreshing}) {
    return HomeLoaded(
      stats ?? this.stats,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [stats.orders.totalOrders, stats.customers.total, isRefreshing];
}

class HomeError extends HomeState {
  final String message;
  final HomeStats? previousStats;

  const HomeError(this.message, {this.previousStats});

  @override
  List<Object?> get props => [message, previousStats];
}