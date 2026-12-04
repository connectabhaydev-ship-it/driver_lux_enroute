import 'package:flutter/widgets.dart';

/// Drops the focus of the screen below when a route is pushed, so a text
/// field that opened (or was focused before) another page isn't refocused
/// — and the keyboard doesn't reopen — when that page pops.
///
/// `unfocus()` clears the old route's remembered focus; the new route still
/// takes focus afterwards (its scope requests focus when it builds).
/// One instance per navigator: the root router and each shell branch.
class FocusResetObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    FocusManager.instance.primaryFocus?.unfocus();
  }
}
