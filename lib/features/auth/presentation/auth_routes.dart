import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/services/navigation_service/router.dart';
import 'args/reset_password_args.dart';
import 'args/vehicle_details_args.dart';
import 'args/verify_otp_args.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/login_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/sign_up_completed_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/vehicle_details_screen.dart';
import 'screens/verify_otp_screen.dart';
import 'screens/welcome_screen.dart';

/// The auth feature's routes. The app router adds [routes] and uses [public]
/// to redirect: signed out → only these; signed in → never these.
@immutable
abstract final class AuthRoutes {
  const AuthRoutes._();

  /// Where a signed-out driver lands. Login for now: there is no driver
  /// social login API, so Welcome (its Google/Apple buttons) is skipped.
  /// Its route stays registered; set this back to Welcome to restore it.
  // TODO(welcome): use WelcomeScreen.routeName once driver social login exists.
  static const String signedOutHome = LoginScreen.routeName;

  static const Set<String> public = {
    WelcomeScreen.routeName,
    LoginScreen.routeName,
    SignUpScreen.routeName,
    VerifyOtpScreen.routeName,
    ForgotPasswordScreen.routeName,
    ResetPasswordScreen.routeName,
    VehicleDetailsScreen.routeName,
    SignUpCompletedScreen.routeName,
  };

  static final List<RouteBase> routes = [
    appRoute(
      path: WelcomeScreen.routeName,
      builder: (_, _) => const WelcomeScreen(),
    ),
    appRoute(
      path: LoginScreen.routeName,
      builder: (_, _) => const LoginScreen(),
    ),
    appRoute(
      path: SignUpScreen.routeName,
      builder: (_, _) => const SignUpScreen(),
    ),
    appRoute(
      path: ForgotPasswordScreen.routeName,
      builder: (_, _) => const ForgotPasswordScreen(),
    ),
    // Screens that need their `extra` go to [signedOutHome] without it (e.g. a
    // restored deep link) instead of crashing on the cast.
    appRoute(
      path: VerifyOtpScreen.routeName,
      redirect: requireExtra<VerifyOtpArgs>(signedOutHome),
      builder: (_, state) =>
          VerifyOtpScreen(args: state.extra! as VerifyOtpArgs),
    ),
    appRoute(
      path: ResetPasswordScreen.routeName,
      redirect: requireExtra<ResetPasswordArgs>(signedOutHome),
      builder: (_, state) =>
          ResetPasswordScreen(args: state.extra! as ResetPasswordArgs),
    ),
    appRoute(
      path: VehicleDetailsScreen.routeName,
      redirect: requireExtra<VehicleDetailsArgs>(signedOutHome),
      builder: (_, state) =>
          VehicleDetailsScreen(args: state.extra! as VehicleDetailsArgs),
    ),
    appRoute(
      path: SignUpCompletedScreen.routeName,
      builder: (_, _) => const SignUpCompletedScreen(),
    ),
  ];
}
