import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/sign_up_param.dart';
import 'package:driver_lux_enroute/features/auth/presentation/args/reset_password_args.dart';
import 'package:driver_lux_enroute/features/auth/presentation/args/vehicle_details_args.dart';
import 'package:driver_lux_enroute/features/auth/presentation/args/verify_otp_args.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/login_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/sign_up_completed_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/vehicle_details_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/verify_otp_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/welcome_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';

void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  Future<void> expectKeys(
    WidgetTester tester,
    Widget screen,
    List<Key> keys,
  ) async {
    await tester.pumpWidget(authApp(screen));
    await tester.pump();
    for (final key in keys) {
      await tester.dragUntilVisible(
        find.byKey(key),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  }

  testWidgets(
    'AuthWidgetKeys are wired: Welcome',
    (tester) => expectKeys(tester, const WelcomeScreen(), const [
      AuthWidgetKeys.welcomePage,
      AuthWidgetKeys.welcomeTaglineText,
      AuthWidgetKeys.welcomeEmailButton,
      AuthWidgetKeys.welcomeAppleButton,
      AuthWidgetKeys.welcomeGoogleButton,
      AuthWidgetKeys.welcomeSignUpLink,
    ]),
  );

  testWidgets(
    'AuthWidgetKeys are wired: Login',
    (tester) => expectKeys(tester, const LoginScreen(), const [
      AuthWidgetKeys.loginPage,
      AuthWidgetKeys.loginEmailField,
      AuthWidgetKeys.loginPasswordField,
      AuthWidgetKeys.loginForgotPasswordLink,
      AuthWidgetKeys.loginButton,
      AuthWidgetKeys.loginSignUpLink,
      AuthWidgetKeys.termsLink,
      AuthWidgetKeys.privacyLink,
    ]),
  );

  testWidgets(
    'AuthWidgetKeys are wired: Sign up',
    (tester) => expectKeys(tester, const SignUpScreen(), const [
      AuthWidgetKeys.signUpPage,
      AuthWidgetKeys.signUpFullNameField,
      AuthWidgetKeys.signUpEmailField,
      AuthWidgetKeys.signUpPhoneField,
      AuthWidgetKeys.signUpPasswordField,
      AuthWidgetKeys.signUpTermsCheckbox,
      AuthWidgetKeys.signUpCreateAccountButton,
      AuthWidgetKeys.signUpLoginLink,
    ]),
  );

  testWidgets(
    'AuthWidgetKeys are wired: Verify code',
    (tester) => expectKeys(
      tester,
      const VerifyOtpScreen(
        args: VerifyOtpArgs(
          recipient: '+15551234567',
          purpose: OtpPurpose.signUp,
          channel: OtpChannel.phone,
        ),
      ),
      const [
        AuthWidgetKeys.verifyOtpPage,
        AuthWidgetKeys.verifyOtpVerifyButton,
        AuthWidgetKeys.verifyOtpChangeLink,
      ],
    ),
  );

  testWidgets(
    'AuthWidgetKeys are wired: Forgot password',
    (tester) => expectKeys(tester, const ForgotPasswordScreen(), const [
      AuthWidgetKeys.forgotPasswordPage,
      AuthWidgetKeys.forgotPasswordPhoneField,
      AuthWidgetKeys.forgotPasswordSendButton,
    ]),
  );

  testWidgets(
    'AuthWidgetKeys are wired: Reset password',
    (tester) => expectKeys(
      tester,
      const ResetPasswordScreen(
        args: ResetPasswordArgs(mobile: '+15551234567', resetToken: 't'),
      ),
      const [
        AuthWidgetKeys.resetPasswordPage,
        AuthWidgetKeys.resetPasswordField,
        AuthWidgetKeys.resetPasswordConfirmField,
        AuthWidgetKeys.resetPasswordToggle,
        AuthWidgetKeys.resetPasswordConfirmToggle,
        AuthWidgetKeys.resetPasswordButton,
      ],
    ),
  );

  testWidgets(
    'AuthWidgetKeys are wired: Vehicle details',
    (tester) => expectKeys(
      tester,
      const VehicleDetailsScreen(
        args: VehicleDetailsArgs(
          account: SignUpParams(
            fullName: 'Alex',
            email: 'a@b.co',
            phone: '+15551234567',
            password: 'Secret#1',
            otpToken: '1',
          ),
        ),
      ),
      [
        AuthWidgetKeys.vehicleDetailsPage,
        AuthWidgetKeys.vehicleDetailsVehicleTypeField,
        AuthWidgetKeys.vehicleDetailsVehicleMakeField,
        for (final d in DriverDocument.values)
          AuthWidgetKeys.vehicleDetailsDocumentTile(d),
        AuthWidgetKeys.vehicleDetailsPlateNumberField,
        AuthWidgetKeys.vehicleDetailsContinueButton,
      ],
    ),
  );

  testWidgets(
    'AuthWidgetKeys are wired: Sign-up completed',
    (tester) => expectKeys(tester, const SignUpCompletedScreen(), const [
      AuthWidgetKeys.signUpCompletedPage,
      AuthWidgetKeys.signUpCompletedTitleText,
      AuthWidgetKeys.signUpCompletedMessageText,
      AuthWidgetKeys.signUpCompletedGoHomeButton,
    ]),
  );

  testWidgets('Vehicle details: vehicle type options are keyed', (
    tester,
  ) async {
    await tester.pumpWidget(
      authApp(
        const VehicleDetailsScreen(
          args: VehicleDetailsArgs(
            account: SignUpParams(
              fullName: 'Alex',
              email: 'a@b.co',
              phone: '+15551234567',
              password: 'Secret#1',
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(AuthWidgetKeys.vehicleDetailsVehicleTypeField));
    await tester.pumpAndSettle();
    for (final type in VehicleType.values) {
      expect(
        find.byKey(AuthWidgetKeys.vehicleDetailsVehicleTypeOption(type)),
        findsOneWidget,
      );
    }
  });

  testWidgets('Login: empty submit shows validation errors and calls nothing', (
    tester,
  ) async {
    final repo = await setUpAuthScreens();
    await tester.pumpWidget(authApp(const LoginScreen()));
    await tester.dragUntilVisible(
      find.byKey(AuthWidgetKeys.loginButton),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.tap(find.byKey(AuthWidgetKeys.loginButton));
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(repo.calls, isEmpty);
  });
}
