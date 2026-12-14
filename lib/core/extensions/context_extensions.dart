import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/app_breakpoints.dart';
import '../localization/l10n/app_localizations.dart';
import '../utils/date_time_utils.dart';

extension ThemeContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}

extension LocalizationContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// "Tue, 13 Oct · 9:00 AM" (pickup time on trip cards, details and the
  /// booking confirmation).
  String pickupDateTime(DateTime at) => l10n.kTripDateTime(
    DateTimeUtils.format(at, 'EEE, d MMM'),
    DateTimeUtils.format(at, _timePattern),
  );

  /// "1:30 PM" today, else "Tue, 13 Oct · 1:30 PM".
  String dayAwareTime(DateTime at, {DateTime? now}) =>
      DateTimeUtils.isSameDay(at, now ?? DateTime.now())
      ? DateTimeUtils.format(at, _timePattern)
      : pickupDateTime(at);

  /// Under a chat message: "Now" within a minute, else "10:24 AM".
  String chatTime(DateTime at, {DateTime? now}) =>
      (now ?? DateTime.now()).difference(at).inMinutes < 1
      ? l10n.kNow
      : DateTimeUtils.format(at, _timePattern);

  /// A chat day divider: "Today", "Yesterday", else "13 Oct 2026".
  String chatDay(DateTime day, {DateTime? now}) {
    final today = now ?? DateTime.now();
    if (DateTimeUtils.isSameDay(day, today)) return l10n.kToday;
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    if (DateTimeUtils.isSameDay(day, yesterday)) return l10n.kYesterday;
    return DateTimeUtils.format(day, 'd MMM yyyy');
  }

  static const String _timePattern = 'h:mm a';
}

extension MediaQueryContextX on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);

  /// Bottom inset a scroll view pads by so its end clears whatever covers
  /// it (home indicator, or the bottom nav when the shell extends its body).
  double get bottomInset => MediaQuery.paddingOf(this).bottom;
  bool get isKeyboardOpen => MediaQuery.viewInsetsOf(this).bottom > 0;

  /// Material 3 window size class for responsive layouts.
  WindowSizeClass get windowSizeClass => AppBreakpoints.of(this);
}

extension FocusContextX on BuildContext {
  /// Drops focus from the focused field. Unfocuses the field itself, not the
  /// route's scope: a scope keeps its last focused child and gives it focus
  /// back when a sheet or dialog above it closes.
  void unfocus() => FocusManager.instance.primaryFocus?.unfocus();
}
