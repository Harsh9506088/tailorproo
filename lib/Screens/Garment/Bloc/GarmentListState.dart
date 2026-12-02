import 'package:equatable/equatable.dart';
import '../Data/Models/GarmentModel.dart';

enum GarmentListStatus { initial, loading, loadingMore, success, failure }

class GarmentListState extends Equatable {
  const GarmentListState({
    this.status = GarmentListStatus.initial,
    this.garments = const [],
    this.currentPage = 1,
    this.limit = 10,
    this.hasNextPage = true,
    this.totalCount = 0,
    this.errorMessage,
  });

  final GarmentListStatus status;
  final List<GarmentModel> garments;
  final int currentPage;
  final int limit;
  final bool hasNextPage;
  final int totalCount;
  final String? errorMessage;

  GarmentListState copyWith({
    GarmentListStatus? status,
    List<GarmentModel>? garments,
    int? currentPage,
    int? limit,
    bool? hasNextPage,
    int? totalCount,
    String? errorMessage,
  }) {
    return GarmentListState(
      status: status ?? this.status,
      garments: garments ?? this.garments,
      currentPage: currentPage ?? this.currentPage,
      limit: limit ?? this.limit,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      totalCount: totalCount ?? this.totalCount,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, garments, currentPage, limit, hasNextPage, totalCount, errorMessage];
}