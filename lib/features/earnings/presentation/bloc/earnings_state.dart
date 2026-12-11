import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/network.dart';
import '../../domain/entities/earnings_overview.dart';

/// Earnings tab: the weeks, the selected week and the opened weeks (cached),
/// the load status and the last error (toasted once).
@immutable
class EarningsState extends Equatable {
  const EarningsState({
    this.overview,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
  });

  /// Null before it first loads.
  final EarningsOverview? overview;
  final ApiStatus apiStatus;

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  /// Nothing to show yet: the screen shows its skeleton.
  bool get isFirstLoad =>
      overview == null && (apiStatus.isLoading || apiStatus.isInitial);

  /// A week was picked and its rides are loading (no data for it yet).
  bool get isWeekLoading =>
      overview?.selectedWeek != null &&
      overview?.shown == null &&
      apiStatus.isLoading;

  /// The banner and list show their skeleton.
  bool get showSkeleton => isFirstLoad || isWeekLoading;

  EarningsState copyWith({
    EarningsOverview? overview,
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
  }) => EarningsState(
    overview: overview ?? this.overview,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [overview, apiStatus, errorMessage];
}
