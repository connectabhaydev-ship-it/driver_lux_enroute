import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the rides feature (`lib/features/rides`). Every value starts with `rides_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class RidesWidgetKeys {
  const RidesWidgetKeys._();

  // ══ Feature: Rides

  // ── Screen: Upcoming Rides | lib/features/rides/presentation/screens/upcoming_rides_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-08
  static const page = ValueKey<String>('rides_upcomingRides_page');
}
