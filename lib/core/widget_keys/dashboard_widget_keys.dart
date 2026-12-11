import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the dashboard feature (`lib/features/dashboard`). Every value starts with `dashboard_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class DashboardWidgetKeys {
  const DashboardWidgetKeys._();

  // ══ Feature: Dashboard

  // ── Screen: Dashboard shell | lib/features/dashboard/presentation/screens/dashboard_shell.dart
  /// Page root | Scaffold | wait | added 2026-12-08
  static const page = ValueKey<String>('dashboard_shell_page');

  // ── Screen: On-trip card | lib/features/dashboard/presentation/widgets/on_trip_cards.dart
  /// Floating ride card by booking id, opens Active Ride | PressableContainer | tap | added 2026-12-11
  static ValueKey<String> onTripCard(String id) =>
      ValueKey<String>('dashboard_onTrip_rideCard_$id');

  /// Booking type by booking id ("Pickup / Drop Off", "Hourly · 3 hours") | AppToneBadge | read | added 2026-12-11
  static ValueKey<String> onTripBookingType(String id) =>
      ValueKey<String>('dashboard_onTrip_bookingType_$id');

  /// Addresses by booking id (pickup only on hourly rides) | RouteStops | read | added 2026-12-11
  static ValueKey<String> onTripRoute(String id) =>
      ValueKey<String>('dashboard_onTrip_route_$id');

  /// Swipeable cards when several rides are under way | PageView | scroll | added 2026-12-11
  static const onTripCarousel = ValueKey<String>('dashboard_onTrip_carousel');
}
