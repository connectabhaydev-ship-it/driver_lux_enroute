import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../features/splash/presentation/screens/splash_screen.dart';
import '../../../injection_container.dart';
import 'focus_reset_observer.dart';
import 'route_logger.dart';

/// Single app router. Features expose their routes; they're composed here.
// TODO(auth): add the auth routes, `refreshListenable` on
// `BaseAuthService.authState` and the session redirect (signed out → auth,
// signed in → dashboard) once the auth feature exists.
// TODO(dashboard): add the driver dashboard shell (Home, Rides, Earnings,
// History, Settings tabs).
final GoRouter router = RouteLogger.attach(
  GoRouter(
    navigatorKey: navigationService.navigatorStateKey,
    initialLocation: SplashScreen.routeName,
    observers: [FocusResetObserver()],
    routes: [
      appRoute(
        path: SplashScreen.routeName,
        builder: (_, _) => const SplashScreen(),
      ),
    ],
  ),
);

/// Shared route helper — page transitions come from the theme.
/// [parentNavigatorKey]: e.g. the root navigator, so a screen under a tab
/// covers the bottom nav. [redirect]: e.g. leave a screen opened without
/// its required `extra`.
GoRoute appRoute({
  required String path,
  required Widget Function(BuildContext, GoRouterState) builder,
  List<RouteBase> routes = const [],
  GlobalKey<NavigatorState>? parentNavigatorKey,
  GoRouterRedirect? redirect,
}) => GoRoute(
  path: path,
  builder: builder,
  routes: routes,
  parentNavigatorKey: parentNavigatorKey,
  redirect: redirect,
);

/// Route-level guard: a screen opened without its `extra` of type [T] (e.g.
/// a restored deep link) goes to [fallback]. go_router also runs a parent's
/// redirect when one of its child routes opens, with the child's `extra`, so
/// the guard only checks when the route itself is the destination.
GoRouterRedirect requireExtra<T>(String fallback) =>
    (_, state) => state.uri.path != state.matchedLocation || state.extra is T
    ? null
    : fallback;
