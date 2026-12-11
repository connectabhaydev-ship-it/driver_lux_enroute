import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'earnings_week.dart';
import 'earnings_week_details.dart';

/// What the Earnings tab shows: every week from the summary,
/// the selected week (the latest by default) and the details of each week
/// opened so far, by `weekString`.
@immutable
class EarningsOverview extends Equatable {
  const EarningsOverview({
    this.weeks = const [],
    this.selectedWeek,
    this.details = const {},
  });

  final List<EarningsWeek> weeks;

  /// Null when the driver has no weeks.
  final String? selectedWeek;
  final Map<String, EarningsWeekDetails> details;

  /// The newest week (the first), or null without weeks.
  String? get latestWeek => weeks.isEmpty ? null : weeks.first.weekString;

  /// No week picked other than the latest.
  bool get isOnLatestWeek => selectedWeek == latestWeek;

  /// The selected week's details, or null until they load.
  EarningsWeekDetails? get shown =>
      selectedWeek == null ? null : details[selectedWeek];

  /// The selected week's summary item, or null.
  EarningsWeek? get selected => weekOf(selectedWeek);

  /// The summary item of [weekString], or null.
  EarningsWeek? weekOf(String? weekString) =>
      weeks.where((w) => w.weekString == weekString).firstOrNull;

  /// The banner total: the selected week's details total, else its summary
  /// total, else the sum of its rides (0 without weeks).
  num get total =>
      shown?.totalDriverAmount ??
      selected?.totalAmount ??
      shown?.rides.fold<num>(0, (sum, r) => sum + (r.driverAmount ?? 0)) ??
      0;

  EarningsOverview copyWith({
    String? selectedWeek,
    Map<String, EarningsWeekDetails>? details,
  }) => EarningsOverview(
    weeks: weeks,
    selectedWeek: selectedWeek ?? this.selectedWeek,
    details: details ?? this.details,
  );

  @override
  List<Object?> get props => [weeks, selectedWeek, details];
}
