import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// System bar styles: the app draws edge to edge, with a transparent status
/// bar and a transparent navigation (home-indicator) bar on every screen.
///
/// Use [light] over dark content (photo headers, splash) and [dark] over
/// light content, via `AnnotatedRegion<SystemUiOverlayStyle>`. Never use
/// `SystemUiOverlayStyle.light/dark` directly: they paint the Android
/// navigation bar black.
@immutable
abstract final class AppSystemUi {
  const AppSystemUi._();

  /// Light icons, for dark content behind the bars.
  static const SystemUiOverlayStyle light = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarContrastEnforced: false,
    systemStatusBarContrastEnforced: false,
  );

  /// Dark icons, for light content behind the bars (the default).
  static const SystemUiOverlayStyle dark = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
    systemStatusBarContrastEnforced: false,
  );

  /// Called once at startup: edge-to-edge with the default [dark] style.
  static Future<void> apply() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(dark);
  }
}
