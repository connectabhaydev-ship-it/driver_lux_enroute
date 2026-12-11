import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/presentation/auth_routes.dart';
import '../../../features/chat/presentation/chat_routes.dart';
import '../../../features/dashboard/presentation/dashboard_routes.dart';
import '../../../features/splash/presentation/screens/splash_screen.dart';
import '../../../injection_container.dart';
import '../../constants/route_paths.dart';
import '../../widgets/page_not_found_screen.dart';
import '../auth_service/base_auth_service.dart';
import 'common_routes.dart';
import 'focus_reset_observer.dart';
import 'route_logger.dart';

/// Single app router. Features expose their routes (e.g. [AuthRoutes]);
/// they're composed here. Redirects follow the session
/// (`BaseAuthService.authState`): signed out → Welcome, signed in → the dashboard.
final GoRouter router = RouteLogger.attach(
  GoRouter(
    navigatorKey: navigationService.navigatorStateKey,
    initialLocation: SplashScreen.routeName,
    observers: [FocusResetObserver()],
    refreshListenable: getIt<BaseAuthService>().authState,
    redirect: (_, state) => sessionRedirect(
      state,
      signedIn: getIt<BaseAuthService>().isAuthenticated,
    ),
    errorBuilder: (_, _) =>
        pageNotFound(signedIn: getIt<BaseAuthService>().isAuthenticated),
    routes: [
      appRoute(
        path: SplashScreen.routeName,
        builder: (_, _) => const SplashScreen(),
      ),
      ...AuthRoutes.routes,
      DashboardRoutes.shell,
      ...ChatRoutes.routes,
      ...CommonRoutes.routes,
    ],
  ),
);

/// Where a signed-in driver lands: History, on its Upcoming list (offers and
/// rides first).
const String signedInHome = RoutePaths.history;

/// Shown for a location without a route. Its button goes through `/splash`,
/// which forwards by session (History or Login).
Widget pageNotFound({required bool signedIn}) => PageNotFoundScreen(
  homeLocation: SplashScreen.routeName,
  signedIn: signedIn,
);

/// [authRedirect] for every known location. An unknown one stays, signed in or
/// out, so [pageNotFound] can show it.
String? sessionRedirect(GoRouterState state, {required bool signedIn}) =>
    state.error != null
    ? null
    : authRedirect(location: state.matchedLocation, signedIn: signedIn);

/// Where to go for [location]; null = stay. The native splash covers start-up,
/// so `/splash` forwards at once (the session is restored before `runApp`).
String? authRedirect({required String location, required bool signedIn}) {
  if (location == SplashScreen.routeName) {
    return signedIn ? signedInHome : AuthRoutes.signedOutHome;
  }
  // Shared screens (web page, image viewer) open in either state.
  if (CommonRoutes.open.contains(location)) return null;
  final isPublic = AuthRoutes.public.contains(location);
  if (!signedIn && !isPublic) return AuthRoutes.signedOutHome;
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
