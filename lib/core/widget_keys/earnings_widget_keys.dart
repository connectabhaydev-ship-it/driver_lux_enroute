import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the earnings feature (`lib/features/earnings`). Every value starts with `earnings_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class EarningsWidgetKeys {
  const EarningsWidgetKeys._();

  // ══ Feature: Earnings

  // ── Screen: Earnings | lib/features/earnings/presentation/screens/earnings_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-08
  static const page = ValueKey<String>('earnings_earnings_page');

  /// Filter action (opens the filter sheet) | AppTextLink | tap | added 2026-12-08
  static const filterButton = ValueKey<String>(
    'earnings_earnings_filterButton',
  );

  /// Scrollable content | CustomScrollView | scroll | added 2026-12-08
  static const scrollView = ValueKey<String>('earnings_earnings_scrollView');

  /// Total earnings amount | Text | read | added 2026-12-08
  static const totalEarningsText = ValueKey<String>(
    'earnings_earnings_totalEarningsText',
  );

  /// Total earnings loading dots | LoadingDots | read | added 2026-12-12
  static const totalEarningsLoading = ValueKey<String>(
    'earnings_earnings_totalEarningsLoading',
  );

  /// "Latest Transactions" title (latest week with rides only) | Text | read | added 2026-12-08
  static const latestTransactionsTitle = ValueKey<String>(
    'earnings_earnings_latestTransactionsTitle',
  );

  /// Selected week (opens the filter sheet) | EarningsWeekSummary | tap | added 2026-12-08
  static const weekSummary = ValueKey<String>('earnings_earnings_weekSummary');

  /// Selected week's dates | Text | read | added 2026-12-08
  static const selectedWeekText = ValueKey<String>(
    'earnings_earnings_selectedWeekText',
  );

  // removed 2026-12-11: earnings_earnings_selectedFilterText (no status filter any more)

  /// Selected week's payout status (Paid / Pending) | AppStatusLabel | read | added 2026-12-08
  static const weekStatusBadge = ValueKey<String>(
    'earnings_earnings_weekStatusBadge',
  );

  /// No transactions yet | AppEmptyState | read | added 2026-12-08
  static const emptyState = ValueKey<String>('earnings_earnings_emptyState');

  /// Transaction card by booking id | EarningsTransactionCard | read | added 2026-12-08
  static ValueKey<String> transactionCard(String id) =>
      ValueKey<String>('earnings_earnings_transactionCard_$id');

  /// Transaction amount by booking id | Text | read | added 2026-12-08
  static ValueKey<String> transactionAmountText(String id) =>
      ValueKey<String>('earnings_earnings_transactionAmountText_$id');

  // ── Screen: Filter sheet | lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart
  /// Sheet root | EarningsFilterSheet | wait | added 2026-12-08
  static const filterSheet = ValueKey<String>('earnings_filterSheet_sheet');

  /// "Latest week" (only on an older week) | AppTextLink | tap | added 2026-12-08
  static const clearFiltersButton = ValueKey<String>(
    'earnings_filterSheet_clearFiltersButton',
  );

  // removed 2026-12-11: earnings_filterSheet_statusSegmented (each week shows its own status)
  // removed 2026-12-11: common_segmentedControl_option_pending (Earnings status buttons removed)
  // removed 2026-12-11: common_segmentedControl_option_paid (Earnings status buttons removed)
  // removed 2026-12-11: common_segmentedControl_option_all (no All option; every week is always listed)

  /// Week chips row (scrolls horizontally) | SingleChildScrollView | scroll | added 2026-12-08
  static const weekList = ValueKey<String>('earnings_filterSheet_weekList');

  /// Week chip by weekString | AppChip | tap | added 2026-12-08
  static ValueKey<String> weekChip(String week) =>
      ValueKey<String>('earnings_filterSheet_weekChip_$week');

  /// "Show earnings" | AppButton | tap | added 2026-12-08
  static const applyFiltersButton = ValueKey<String>(
    'earnings_filterSheet_applyFiltersButton',
  );

  /// "No weeks yet" | Text | read | added 2026-12-08
  static const noWeeksText = ValueKey<String>(
    'earnings_filterSheet_noWeeksText',
  );
}
