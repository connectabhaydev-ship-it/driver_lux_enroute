import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/presentation/auth_routes.dart';
import '../../../features/auth/presentation/screens/welcome_screen.dart';
import '../../../features/splash/presentation/screens/splash_screen.dart';
import '../../../injection_container.dart';
import '../auth_service/base_auth_service.dart';
import 'focus_reset_observer.dart';
import 'route_logger.dart';

/// Single app router. Features expose their routes (e.g. [AuthRoutes]);
/// they're composed here. Redirects follow the session
/// (`BaseAuthService.authState`): signed out → Welcome, signed in → home.
// TODO(dashboard): add the driver dashboard shell (Home, Rides, Earnings,
// History, Settings tabs) and point [signedInHome] at it.
final GoRouter router = RouteLogger.attach(
  GoRouter(
    navigatorKey: navigationService.navigatorStateKey,
    initialLocation: SplashScreen.routeName,
    observers: [FocusResetObserver()],
    refreshListenable: getIt<BaseAuthService>().authState,
    redirect: (_, state) => authRedirect(
      location: state.matchedLocation,
      signedIn: getIt<BaseAuthService>().isAuthenticated,
    ),
    routes: [
      appRoute(
        path: SplashScreen.routeName,
        builder: (_, _) => const SplashScreen(),
      ),
      ...AuthRoutes.routes,
    ],
  ),
);

/// Where a signed-in driver lands. The dashboard doesn't exist yet, so this
/// is the splash (placeholder).
const String signedInHome = SplashScreen.routeName;

/// Where to go for [location]; null = stay. The native splash covers start-up,
/// so `/splash` forwards at once (the session is restored before `runApp`).
String? authRedirect({required String location, required bool signedIn}) {
  if (location == SplashScreen.routeName) {
    return signedIn ? null : WelcomeScreen.routeName;
  }
  final isPublic = AuthRoutes.public.contains(location);
  if (!signedIn && !isPublic) return WelcomeScreen.routeName;
  if (signedIn && isPublic) return signedInHome;
  return null;
}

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
