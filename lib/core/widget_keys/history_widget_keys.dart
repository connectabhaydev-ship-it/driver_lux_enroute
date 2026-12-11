import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the history feature (`lib/features/history`). Every value starts with `history_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class HistoryWidgetKeys {
  const HistoryWidgetKeys._();

  // ══ Feature: History

  // ── Screen: History | lib/features/history/presentation/screens/history_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-08
  static const page = ValueKey<String>('history_history_page');

  /// Upcoming / Completed / Cancelled tabs | AppSegmentedControl | tap | added 2026-12-09
  static const tabsSegmented = ValueKey<String>(
    'history_history_tabsSegmented',
  );

  /// Ride list by tab (completed, cancelled) | CustomScrollView | scroll | added 2026-12-09
  static ValueKey<String> scrollView(String tab) =>
      ValueKey<String>('history_history_scrollView_$tab');

  // removed 2026-12-11: history_history_scrollView_ongoing (Upcoming replaced Ongoing: rides_upcomingRides_scrollView)

  /// No rides on a tab, by tab (completed, cancelled) | AppEmptyState | read | added 2026-12-09
  static ValueKey<String> emptyState(String tab) =>
      ValueKey<String>('history_history_emptyState_$tab');

  // removed 2026-12-11: history_history_emptyState_ongoing (Upcoming replaced Ongoing: rides_upcomingRides_emptyState)

  /// Ride card by booking id | RideSummaryCard | read | added 2026-12-09
  static ValueKey<String> rideCard(String id) =>
      ValueKey<String>('history_history_rideCard_$id');

  /// Ride status by booking id | AppStatusLabel | read | added 2026-12-09
  static ValueKey<String> statusLabel(String id) =>
      ValueKey<String>('history_history_statusLabel_$id');

  /// Ride's fare total by booking id | Text | read | added 2026-12-09
  static ValueKey<String> amountText(String id) =>
      ValueKey<String>('history_history_amountText_$id');
}
