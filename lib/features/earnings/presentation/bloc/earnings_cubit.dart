import 'package:dartz/dartz.dart' show Either;
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../data/models/earnings_week_details_model.dart';
import '../../data/models/earnings_week_model.dart';
import '../../domain/entities/earnings_overview.dart';
import '../../domain/entities/earnings_week_details.dart';
import '../../domain/use_cases/earnings_use_case.dart';
import 'earnings_state.dart';

/// Earnings per filter (All / Pending / Paid): the weeks, the selected week
/// (latest by default) and each opened week's rides, cached so the tab opens
/// with the last data. A filter or week is fetched only the first time it's
/// shown without cached data; switching back never refetches. Pull to
/// refresh reloads the selected filter and week silently (shown data stays;
/// a failure is a toast).
class EarningsCubit extends HydratedCubit<EarningsState> {
  EarningsCubit({required EarningsUseCase earningsUseCase})
    : _earnings = earningsUseCase,
      super(const EarningsState());

  final EarningsUseCase _earnings;

  /// First open: fetches the selected filter only without cached data.
  Future<void> load() => _loadIfMissing(state.filter);

  /// Shows [filter]; fetches it the first time.
  Future<void> selectFilter(EarningsFilter filter) async {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter));
    await _loadIfMissing(filter);
  }

  /// Shows [week] of the selected filter; fetches its rides the first time.
  /// On a failure the previous week stays selected.
  Future<void> selectWeek(String week) async {
    final filter = state.filter;
    final overview = state.overview;
    if (overview == null ||
        week == overview.selectedWeek ||
        state.loading.contains(filter)) {
      return;
    }
    _put(filter, overview.copyWith(selectedWeek: week));
    if (overview.details.containsKey(week)) return;
    await _run(
      filter,
      () => _earnings.getWeekDetails(week, filter),
      onSuccess: (EarningsWeekDetails details) {
        final current = state.overviews[filter] ?? overview;
        return current.copyWith(details: {...current.details, week: details});
      },
      onError: () => _put(filter, overview),
    );
  }

  /// Loads [filter]'s weeks without showing it (filter sheet draft).
  Future<void> preload(EarningsFilter filter) => _loadIfMissing(filter);

  /// Applies the filter sheet: shows [filter], on [week] when given.
  Future<void> applyFilters(EarningsFilter filter, {String? week}) async {
    await selectFilter(filter);
    if (week != null) await selectWeek(week);
  }

  /// Back to the default: All, on its latest week. Other statuses also go
  /// back to their latest week (refetched later if its rides aren't cached).
  Future<void> clearFilters() async {
    emit(
      state.copyWith(
        overviews: {
          for (final MapEntry(key: f, value: o) in state.overviews.entries)
            if (f == EarningsFilter.all || o.isOnLatestWeek)
              f: o
            else if (o.details.containsKey(o.latestWeek))
              f: o.copyWith(selectedWeek: o.latestWeek),
        },
      ),
    );
    await selectFilter(EarningsFilter.all);
    final latest = state.overview?.latestWeek;
    if (latest != null) await selectWeek(latest);
  }

  /// Pull to refresh: the selected filter's weeks and selected week again.
  Future<void> refresh() {
    final filter = state.filter;
    return _fetch(filter, week: state.overview?.selectedWeek);
  }

  Future<void> _loadIfMissing(EarningsFilter filter) async {
    if (state.overviews.containsKey(filter)) return;
    await _fetch(filter);
  }

  Future<void> _fetch(EarningsFilter filter, {String? week}) => _run(
    filter,
    () => _earnings.getOverview(filter, week: week),
    onSuccess: (EarningsOverview overview) => overview,
  );

  void _put(EarningsFilter filter, EarningsOverview overview) =>
      emit(state.copyWith(overviews: {...state.overviews, filter: overview}));

  /// Runs one request for [filter] (one at a time per filter), storing what
  /// [onSuccess] makes of the result; [onError] undoes a pending change.
  Future<void> _run<T>(
    EarningsFilter filter,
    Future<Either<Exception, T>> Function() call, {
    required EarningsOverview Function(T) onSuccess,
    void Function()? onError,
  }) async {
    if (state.loading.contains(filter)) return;
    emit(
      state.copyWith(
        loading: {...state.loading, filter},
        apiStatus: ApiStatus.loading,
        clearError: true,
      ),
    );
    final result = await call();
    if (isClosed) return;
    final loading = {...state.loading}..remove(filter);
    final pending = loading.isNotEmpty ? ApiStatus.loading : null;
    result.fold(
      (e) {
        onError?.call();
        emit(
          state.copyWith(
            loading: loading,
            apiStatus: pending ?? ApiStatus.error,
            errorMessage: e is RequestCancelledException ? null : e.toString(),
          ),
        );
      },
      (value) => emit(
        state.copyWith(
          overviews: {...state.overviews, filter: onSuccess(value)},
          loading: loading,
          apiStatus: pending ?? ApiStatus.success,
        ),
      ),
    );
  }

  /// Restores the data per filter only (All selected, no status or error);
  /// null on bad data.
  @override
  EarningsState? fromJson(Map<String, dynamic> json) {
    try {
      final byFilter = json['overviews'] as Map<String, dynamic>? ?? const {};
      return EarningsState(
        overviews: {
          for (final MapEntry(:key, :value) in byFilter.entries)
            ?EarningsFilter.values.asNameMap()[key]: _overviewFromJson(
              value as Map<String, dynamic>,
            ),
        },
      );
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(EarningsState state) {
    if (state.overviews.isEmpty) return null;
    return {
      'overviews': {
        for (final MapEntry(:key, :value) in state.overviews.entries)
          key.name: _overviewToJson(value),
      },
    };
  }

  static EarningsOverview _overviewFromJson(Map<String, dynamic> json) {
    final details = json['details'] as Map<String, dynamic>? ?? const {};
    return EarningsOverview(
      weeks: EarningsWeekModel.listFromJson(json['weeks']),
      selectedWeek: json['selectedWeek'] as String?,
      details: {
        for (final MapEntry(:key, :value) in details.entries)
          key: EarningsWeekDetailsModel.fromJson(
            value as Map<String, dynamic>,
            weekString: key,
          ),
      },
    );
  }

  static Map<String, dynamic> _overviewToJson(EarningsOverview overview) => {
    'weeks': [
      for (final w in overview.weeks) EarningsWeekModel.fromEntity(w).toJson(),
    ],
    'selectedWeek': overview.selectedWeek,
    'details': {
      for (final MapEntry(:key, :value) in overview.details.entries)
        key: EarningsWeekDetailsModel.fromEntity(value).toJson(),
    },
  };
}
