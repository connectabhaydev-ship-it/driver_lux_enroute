import 'dart:async';

import 'package:go_router/go_router.dart';

import '../../../../features/splash/presentation/screens/splash_screen.dart';
import '../../../enums/notification_navigation_readiness.dart';
import '../../logger_service/logger_service.dart';
import '../model/push_notification_model.dart';
import 'notification_route.dart';

/// Opens the screen a tapped push points to ([resolveNotificationRoute]).
///
/// A tap can arrive before the app can navigate (cold start: still on the
/// splash screen). Then it's kept as **pending** and opened when the
/// location changes. Only the latest tap is kept; a tap while signed out is
/// dropped ([notificationReadiness]).
class NotificationNavigator {
  NotificationNavigator(this._router, this._isSignedIn) {
    _router.routerDelegate.addListener(_openPending);
  }

  final GoRouter _router;

  /// Whether a session is active (false until the auth feature exists).
  final bool Function() _isSignedIn;
  NotificationRoute? _pending;

  static const String _tag = 'Notifications';

  /// =============================================================
  /// 🚀 Open The Screen For A Tapped Push
  /// =============================================================
  void open(PushNotificationModel push) {
    _pending = resolveNotificationRoute(push);
    _openPending();
  }

  /// Opens the pending route once the app is ready; drops it when it can't.
  void _openPending() {
    final route = _pending;
    if (route == null) return;
    switch (notificationReadiness(
      currentLocation: _currentLocation,
      splashLocation: SplashScreen.routeName,
      signedIn: _isSignedIn(),
    )) {
      case NotificationNavigationReadiness.wait:
        return;
      case NotificationNavigationReadiness.drop:
        _pending = null;
        AppLogger.debug('🧭 Signed out: notification dropped', tag: _tag);
      case NotificationNavigationReadiness.ready:
        // Page not found with no screen below: go_router can't push onto it.
        // Go home first; the route stays pending and opens from there.
        if (_router.routerDelegate.currentConfiguration.isError) {
          _router.go(SplashScreen.routeName);
          return;
        }
        _pending = null;
        final location = route.location;
        // Already there: going again would only rebuild the same screen.
        if (location == _currentLocation) return;
        AppLogger.debug('🧭 Opening $location from a notification', tag: _tag);
        if (route.push) {
          unawaited(_router.push(location));
        } else {
          _router.go(location);
        }
    }
  }

  /// The top screen's location; null before the router has one.
  String? get _currentLocation {
    final current = _router.routerDelegate.currentConfiguration;
    // Page not found: no matches, so `state` would throw.
    if (current.isError) return current.uri.path;
    if (current.isEmpty) return null;
    return _router.state.matchedLocation;
  }
}
