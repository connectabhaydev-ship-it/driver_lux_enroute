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
}
