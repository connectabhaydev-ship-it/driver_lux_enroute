import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../logger_service/logger_service.dart';

/// Logs the current screen (tag `Route`) whenever the location changes:
/// push, pop, redirect and tab switches inside a `StatefulShellRoute`
/// (a `NavigatorObserver` would miss those, as each branch has its own
/// navigator). Debug builds only.
@immutable
abstract final class RouteLogger {
  const RouteLogger._();

  static const String _tag = 'Route';

  /// Returns [router] so it can wrap the router's declaration.
  static GoRouter attach(GoRouter router) {
    if (!kDebugMode) return router;
    String? last;
    router.routerDelegate.addListener(() {
      if (router.routerDelegate.currentConfiguration.isEmpty) return;
      // `state` is the top screen, including ones opened with `push`
      // (the configuration's own `uri` stays on the screen below).
      final state = router.state;
      final location = state.uri.toString();
      if (location == last) return;
      last = location;
      AppLogger.debug('→ $location (${state.fullPath})', tag: _tag);
    });
    return router;
  }
}
