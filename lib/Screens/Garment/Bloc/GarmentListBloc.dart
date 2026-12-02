import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_exceptions.dart';
import '../Data/Models/GarmentModel.dart';
import '../Data/Repository/GarmentRepository.dart';

import 'GarmentListEvent.dart';
import 'GarmentListState.dart';

class GarmentListBloc extends Bloc<GarmentListEvent, GarmentListState> {
  GarmentListBloc(this._repository) : super(const GarmentListState()) {
    on<GarmentListRequested>(_onRequested);
    on<GarmentListLoadMoreRequested>(_onLoadMoreRequested);
    on<GarmentAddedLocally>(_onAddedLocally);
    on<GarmentTemplateAddedLocally>(_onTemplateAddedLocally);
    on<GarmentTemplateRemovedLocally>(_onTemplateRemovedLocally);
    on<GarmentUpdatedLocally>((event, emit) {
      final updated = state.garments
          .map((g) => g.id == event.garment.id ? event.garment : g)
          .toList();
      emit(state.copyWith(garments: updated));
    });

    on<GarmentRemovedLocally>((event, emit) {
      final remaining = state.garments.where((g) => g.id != event.id).toList();
      emit(
        state.copyWith(
          garments: remaining,
          totalCount: state.totalCount > 0 ? state.totalCount - 1 : 0,
        ),
      );
    });
  }

  final GarmentRepository _repository;
  static const int _pageLimit = 10;

  Future<void> _onRequested(
    GarmentListRequested event,
    Emitter<GarmentListState> emit,
  ) async {
    emit(state.copyWith(status: GarmentListStatus.loading));

    try {
      final result = await _repository.getGarments(page: 1, limit: _pageLimit);

      emit(
        state.copyWith(
          status: GarmentListStatus.success,
          garments: result.garments,
          currentPage: result.pagination.page,
          limit: result.pagination.limit,
          hasNextPage: result.pagination.hasNextPage,
          totalCount: result.pagination.total,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: GarmentListStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: GarmentListStatus.failure,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  Future<void> _onLoadMoreRequested(
    GarmentListLoadMoreRequested event,
    Emitter<GarmentListState> emit,
  ) async {
    if (state.status == GarmentListStatus.loadingMore) return;
    if (!state.hasNextPage) return;

    emit(state.copyWith(status: GarmentListStatus.loadingMore));

    try {
      final nextPage = state.currentPage + 1;
      final result = await _repository.getGarments(
        page: nextPage,
        limit: state.limit,
      );

      emit(
        state.copyWith(
          status: GarmentListStatus.success,
          garments: [...state.garments, ...result.garments],
          currentPage: result.pagination.page,
          hasNextPage: result.pagination.hasNextPage,
          totalCount: result.pagination.total,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: GarmentListStatus.success,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: GarmentListStatus.success,
          errorMessage: 'Failed to load more categories.',
        ),
      );
    }
  }

  void _onAddedLocally(
    GarmentAddedLocally event,
    Emitter<GarmentListState> emit,
  ) {
    final garment = event.garment as GarmentModel;
    emit(
      state.copyWith(
        garments: [garment, ...state.garments],
        totalCount: state.totalCount + 1,
      ),
    );
  }

  void _onTemplateAddedLocally(
      GarmentTemplateAddedLocally event,
      Emitter<GarmentListState> emit,
      ) {
    final updatedGarments = state.garments.map((garment) {
      if (garment.id != event.garmentTypeId) return garment;
      return garment.copyWith(
        measurementTemplates: [...garment.measurementTemplates, event.template],
      );
    }).toList();

    emit(state.copyWith(garments: updatedGarments));
  }
  void _onTemplateRemovedLocally(
      GarmentTemplateRemovedLocally event,
      Emitter<GarmentListState> emit,
      ) {
    final updatedGarments = state.garments.map((g) {
      if (g.id == event.garmentTypeId) {
        final updatedTemplates = g.measurementTemplates
            .where((t) => t.id != event.templateId)
            .toList();
        return g.copyWith(measurementTemplates: updatedTemplates);
      }
      return g;
    }).toList();

    emit(state.copyWith(garments: updatedGarments));
  }

}
