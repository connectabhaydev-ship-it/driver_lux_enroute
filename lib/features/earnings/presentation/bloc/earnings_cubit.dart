import 'package:dartz/dartz.dart' show Either;
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/network/network.dart';
import '../../data/models/earnings_week_details_model.dart';
import '../../data/models/earnings_week_model.dart';
import '../../domain/entities/earnings_overview.dart';
import '../../domain/entities/earnings_week_details.dart';
import '../../domain/use_cases/earnings_use_case.dart';
import 'earnings_state.dart';

/// Earnings: the weeks, the selected week (latest by default) and each opened
/// week's rides, cached so the tab opens with the last data. A week is fetched
/// only the first time it's shown; switching back never refetches. Pull to
/// refresh reloads the weeks and the selected one silently (shown data stays;
/// a failure is a toast).
class EarningsCubit extends HydratedCubit<EarningsState> {
  EarningsCubit({required EarningsUseCase earningsUseCase})
    : _earnings = earningsUseCase,
      super(const EarningsState());

  final EarningsUseCase _earnings;

  /// First open: fetches only without cached data.
  Future<void> load() async {
    if (state.overview == null) await refresh();
  }

  /// The last week shown with its rides: where a failed pick goes back to.
  String? _lastShown;

  /// Shows [week]; fetches its rides the first time. Picked while another
  /// request runs, its rides are fetched right after. On a failure the
  /// previous week is selected again.
  Future<void> selectWeek(String week) async {
    final overview = state.overview;
    if (overview == null || week == overview.selectedWeek) return;
    if (overview.shown != null) _lastShown = overview.selectedWeek;
    emit(state.copyWith(overview: overview.copyWith(selectedWeek: week)));
    await _openSelected();
  }

  /// Fetches the selected week's rides while they're missing (the selection
  /// can change during a request).
  Future<void> _openSelected() async {
    while (!isClosed && !state.apiStatus.isLoading) {
      final overview = state.overview;
      final week = overview?.selectedWeek;
      if (overview == null || week == null || overview.shown != null) return;
      await _run(
        () => _earnings.getWeekDetails(week),
        onSuccess: (EarningsWeekDetails details) {
          final current = state.overview ?? overview;
          return current.copyWith(details: {...current.details, week: details});
        },
      );
      if (isClosed) return;
      final current = state.overview;
      if (state.apiStatus.isError && current?.selectedWeek == week) {
        final previous = _lastShown;
        if (current!.details.containsKey(previous)) {
          emit(
            state.copyWith(overview: current.copyWith(selectedWeek: previous)),
          );
        }
        return;
      }
    }
  }

  /// Back to the latest week.
  Future<void> showLatestWeek() async {
    final latest = state.overview?.latestWeek;
    if (latest != null) await selectWeek(latest);
  }

  /// The weeks and the selected week again. On the latest week it moves on to
  /// a newer one, if there is; a week picked meanwhile stays selected.
  Future<void> refresh() async {
    final before = state.overview;
    await _run(
      () => _earnings.getOverview(
        week: (before?.isOnLatestWeek ?? true) ? null : before?.selectedWeek,
      ),
      onSuccess: (EarningsOverview fresh) {
        final current = state.overview;
        final picked = current?.selectedWeek;
        if (picked == before?.selectedWeek || fresh.weekOf(picked) == null) {
          return fresh;
        }
        return fresh.copyWith(
          selectedWeek: picked,
          details: {picked!: ?current?.details[picked], ...fresh.details},
        );
      },
    );
    await _openSelected();
  }

  /// Runs one request (one at a time), storing what [onSuccess] makes of the
  /// result; a failure keeps the data.
  Future<void> _run<T>(
    Future<Either<Exception, T>> Function() call, {
    required EarningsOverview Function(T) onSuccess,
  }) async {
    if (state.apiStatus.isLoading) return;
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final result = await call();
    if (isClosed) return;
    emit(
      result.fold(
        (e) => state.copyWith(
          apiStatus: ApiStatus.error,
          errorMessage: e is RequestCancelledException ? null : e.toString(),
        ),
        (value) => state.copyWith(
          overview: onSuccess(value),
          apiStatus: ApiStatus.success,
        ),
      ),
    );
  }

  /// Restores the data only (no status or error); null on bad data.
  @override
  EarningsState? fromJson(Map<String, dynamic> json) {
    try {
      return EarningsState(
        overview: _overviewFromJson(json['overview'] as Map<String, dynamic>),
      );
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(EarningsState state) {
    final overview = state.overview;
    return overview == null ? null : {'overview': _overviewToJson(overview)};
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
