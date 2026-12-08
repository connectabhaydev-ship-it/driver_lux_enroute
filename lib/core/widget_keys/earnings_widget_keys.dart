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
}
