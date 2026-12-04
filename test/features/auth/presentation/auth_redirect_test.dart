import 'package:driver_lux_enroute/core/services/navigation_service/router.dart';
import 'package:driver_lux_enroute/features/auth/presentation/auth_routes.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/login_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/sign_up_completed_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/vehicle_details_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/welcome_screen.dart';
import 'package:driver_lux_enroute/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('splash: signed out → Welcome; signed in stays (dashboard TODO)', () {
    expect(
      authRedirect(location: SplashScreen.routeName, signedIn: false),
      WelcomeScreen.routeName,
    );
    expect(
      authRedirect(location: SplashScreen.routeName, signedIn: true),
      isNull,
    );
  });

  test('signed out: auth routes stay, anything else → Welcome', () {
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
      WelcomeScreen.routeName,
    );
  });

  test('signed in: auth routes → the signed-in home', () {
    expect(
      authRedirect(location: LoginScreen.routeName, signedIn: true),
      signedInHome,
    );
  });
}
