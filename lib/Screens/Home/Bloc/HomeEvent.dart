import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// First load — shows the full loading state (skeleton).
class FetchHomeStats extends HomeEvent {
  const FetchHomeStats();
}

/// Pull-to-refresh / silent re-fetch — keeps showing existing data
/// while the new numbers come in, instead of flashing back to a skeleton.
class RefreshHomeStats extends HomeEvent {
  const RefreshHomeStats();
}