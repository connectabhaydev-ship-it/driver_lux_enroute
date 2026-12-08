import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../domain/entities/earnings_overview.dart';

/// Earnings tab: the selected filter, each loaded filter's weeks, selected
/// week and opened weeks (cached), the load status and the last error (toasted once).
@immutable
class EarningsState extends Equatable {
  const EarningsState({
    this.filter = EarningsFilter.all,
    this.overviews = const {},
    this.loading = const {},
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
  });

  final EarningsFilter filter;

  /// Loaded data per filter; a filter missing here hasn't loaded yet.
  final Map<EarningsFilter, EarningsOverview> overviews;

  /// Filters being fetched.
  final Set<EarningsFilter> loading;
  final ApiStatus apiStatus;

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  /// The selected filter's data, or null before it first loads.
  EarningsOverview? get overview => overviews[filter];

  /// All statuses on the latest week: nothing to clear.
  bool get isDefaultFilter =>
      filter == EarningsFilter.all && (overview?.isOnLatestWeek ?? true);

  /// Nothing to show yet for the selected filter: the screen shows its
  /// skeleton.
  bool get isFirstLoad =>
      overview == null && (loading.contains(filter) || apiStatus.isInitial);

  /// A week was picked and its rides are loading (no data for it yet).
  bool get isWeekLoading =>
      overview?.selectedWeek != null &&
      overview?.shown == null &&
      loading.contains(filter);

  /// The banner and list show their skeleton.
  bool get showSkeleton => isFirstLoad || isWeekLoading;

  EarningsState copyWith({
    EarningsFilter? filter,
    Map<EarningsFilter, EarningsOverview>? overviews,
    Set<EarningsFilter>? loading,
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
  }) => EarningsState(
    filter: filter ?? this.filter,
    overviews: overviews ?? this.overviews,
    loading: loading ?? this.loading,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    filter,
    overviews,
    loading,
    apiStatus,
    errorMessage,
  ];
}
