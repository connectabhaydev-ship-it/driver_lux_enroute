import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the splash feature (`lib/features/splash`). Every value starts with `splash_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class SplashWidgetKeys {
  const SplashWidgetKeys._();

  // ══ Feature: Splash

  // ── Screen: Splash | lib/features/splash/presentation/screens/splash_screen.dart
  /// Page root | Scaffold | wait
  static const page = ValueKey<String>('splash_splash_page');

  /// Logo, read by screen readers as the app name | Semantics | read
  static const appNameText = ValueKey<String>('splash_splash_appNameText');
}
