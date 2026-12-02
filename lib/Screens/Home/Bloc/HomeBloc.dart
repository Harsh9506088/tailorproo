import 'package:flutter_bloc/flutter_bloc.dart';


import '../Data/Models/HomeModel.dart';
import '../Repository/HomeRepository.dart';
import 'HomeEvent.dart';
import 'HomeState.dart';


class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _repository;

  HomeBloc(this._repository) : super(const HomeInitial()) {
    on<FetchHomeStats>(_onFetch);
    on<RefreshHomeStats>(_onRefresh);
  }

  Future<void> _onFetch(FetchHomeStats event, Emitter<HomeState> emit) async {
    emit(const HomeLoading());
    await _load(emit);
  }

  Future<void> _onRefresh(RefreshHomeStats event, Emitter<HomeState> emit) async {
    final current = state;
    if (current is HomeLoaded) {
      emit(current.copyWith(isRefreshing: true));
    } else {
      emit(const HomeLoading());
    }
    await _load(emit, keepPrevious: current is HomeLoaded ? current.stats : null);
  }

  Future<void> _load(Emitter<HomeState> emit, {HomeStats? keepPrevious}) async {
    try {
      final stats = await _repository.getHomeStats();
      emit(HomeLoaded(stats));
    } catch (e) {
      emit(HomeError(e.toString().replaceFirst('Exception: ', ''), previousStats: keepPrevious));
    }
  }
}