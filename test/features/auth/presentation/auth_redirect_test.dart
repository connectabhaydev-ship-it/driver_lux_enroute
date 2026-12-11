import 'package:driver_lux_enroute/core/services/navigation_service/router.dart';
import 'package:driver_lux_enroute/features/auth/presentation/auth_routes.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/login_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/sign_up_completed_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/vehicle_details_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/welcome_screen.dart';
import 'package:driver_lux_enroute/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'splash: signed out → Login (Welcome skipped); signed in → dashboard',
    () {
      expect(
        authRedirect(location: SplashScreen.routeName, signedIn: false),
        AuthRoutes.signedOutHome,
      );
      expect(
        authRedirect(location: SplashScreen.routeName, signedIn: true),
        signedInHome,
      );
    },
  );

  test('signed out: auth routes stay, anything else → Login', () {
    for (final route in AuthRoutes.public) {
      expect(authRedirect(location: route, signedIn: false), isNull);
    }
    expect(
      AuthRoutes.public,
      containsAll([
        VehicleDetailsScreen.routeName,
        SignUpCompletedScreen.routeName,
      ]),
    );
    expect(
      authRedirect(location: '/anything', signedIn: false),
      AuthRoutes.signedOutHome,
    );
  });

  test('Welcome is skipped but still registered', () {
    expect(AuthRoutes.signedOutHome, LoginScreen.routeName);
    expect(AuthRoutes.public, contains(WelcomeScreen.routeName));
  });

  test('signed in: auth routes → the signed-in home', () {
    expect(
      authRedirect(location: LoginScreen.routeName, signedIn: true),
      signedInHome,
    );
  });

  test('shared screens open signed in or out', () {
    for (final path in ['/static-page', '/web-page', '/image-viewer']) {
      expect(authRedirect(location: path, signedIn: false), isNull);
      expect(authRedirect(location: path, signedIn: true), isNull);
    }
  });
}
