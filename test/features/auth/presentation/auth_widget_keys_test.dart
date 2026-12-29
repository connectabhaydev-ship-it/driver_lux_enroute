import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/driver_entity.dart';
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
      AuthWidgetKeys.signUpPhotoImage,
      CommonWidgetKeys.avatarEditButton,
      AuthWidgetKeys.signUpFullNameField,
      AuthWidgetKeys.signUpEmailField,
      AuthWidgetKeys.signUpPhoneField,
      AuthWidgetKeys.signUpPasswordField,
      AuthWidgetKeys.signUpTermsCheckbox,
      AuthWidgetKeys.signUpTermsLink,
      AuthWidgetKeys.signUpPrivacyLink,
      AuthWidgetKeys.signUpCreateAccountButton,
      AuthWidgetKeys.signUpLoginLink,
    ]),
  );

  testWidgets('Sign up: an empty submit marks the photo and terms at once', (
    tester,
  ) async {
    await tester.pumpWidget(authApp(const SignUpScreen()));
    await tester.pump();
    expect(find.byKey(AuthWidgetKeys.signUpPhotoErrorText), findsNothing);
    expect(find.byKey(AuthWidgetKeys.signUpTermsErrorText), findsNothing);
    final button = find.byKey(AuthWidgetKeys.signUpCreateAccountButton);
    await tester.dragUntilVisible(
      button,
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.tap(button);
    await tester.pump();
    for (final key in [
      AuthWidgetKeys.signUpTermsErrorText,
      AuthWidgetKeys.signUpPhotoErrorText,
    ]) {
      await tester.dragUntilVisible(
        find.byKey(key),
        find.byType(Scrollable).first,
        const Offset(0, 200),
      );
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    // The photo error sits below the edit button, not under it.
    expect(
      tester.getRect(find.byKey(AuthWidgetKeys.signUpPhotoErrorText)).top,
      greaterThanOrEqualTo(
        tester.getRect(find.byKey(CommonWidgetKeys.avatarEditButton)).bottom,
      ),
    );
  });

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
        AuthWidgetKeys.vehicleDetailsVehicleNameField,
        for (final d in DriverDocument.values.where(
          (d) => !d.isPickedOnSignUp && !d.isAirportPermit,
        )) ...[
          AuthWidgetKeys.vehicleDetailsDocumentTile(d),
          if (d.expiryApiKey != null)
            AuthWidgetKeys.vehicleDetailsExpiryField(d),
        ],
        AuthWidgetKeys.vehicleDetailsAirportPermitCheckbox,
        AuthWidgetKeys.vehicleDetailsRegistrationNumberField,
        AuthWidgetKeys.vehicleDetailsPlateNumberField,
        AuthWidgetKeys.vehicleDetailsContinueButton,
      ],
    ),
  );

  testWidgets(
    'AuthWidgetKeys are wired: Vehicle details (Settings edit)',
    (tester) => expectKeys(
      tester,
      const VehicleDetailsScreen(
        args: VehicleDetailsArgs.edit(
          driver: DriverEntity(id: 'd1', fullName: 'Alex', email: 'a@b.co'),
        ),
      ),
      const [
        AuthWidgetKeys.vehicleDetailsPage,
        AuthWidgetKeys.vehicleDetailsSaveButton,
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

  testWidgets('Vehicle details (edit): every stored image is shown', (
    tester,
  ) async {
    const docs = {
      DriverDocument.vehicleImage: 'https://x.co/car.jpg',
      DriverDocument.tcpCertificate: 'https://x.co/tcp.jpg',
      DriverDocument.idCardInsurance: 'https://x.co/idc.jpg',
      DriverDocument.vehicleInspection: 'https://x.co/insp.jpg',
    };
    await tester.pumpWidget(
      authApp(
        const VehicleDetailsScreen(
          args: VehicleDetailsArgs.edit(
            driver: DriverEntity(
              id: 'd1',
              fullName: 'Alex',
              email: 'a@b.co',
              documents: docs,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    for (final MapEntry(:key, :value) in docs.entries) {
      final tile = tester.widget<AppImageUploadTile>(
        find.byKey(AuthWidgetKeys.vehicleDetailsDocumentTile(key)),
      );
      expect(tile.imageUrl, value, reason: key.name);
    }

    // Tapping a filled card shows its remove button; removing empties it.
    final card = find.byKey(
      AuthWidgetKeys.vehicleDetailsDocumentTile(DriverDocument.tcpCertificate),
    );
    final remove = find.byKey(
      AuthWidgetKeys.vehicleDetailsDocumentDeleteButton(
        DriverDocument.tcpCertificate,
      ),
    );
    expect(remove, findsNothing);
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pump();
    expect(remove, findsOneWidget);
    await tester.tap(remove);
    await tester.pump();
    expect(tester.widget<AppImageUploadTile>(card).imageUrl, isNull);
    expect(remove, findsNothing);
  });

  testWidgets('Vehicle details: an empty submit shows errors under the cards '
      'and scrolls to the first', (tester) async {
    await tester.pumpWidget(
      authApp(
        const VehicleDetailsScreen(
          args: VehicleDetailsArgs(
            account: SignUpParams(
              fullName: 'Alex',
              email: 'a@b.co',
              phone: '+15551234567',
              password: 'Secret#1',
              profilePicPath: 'photo.jpg',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    Finder error(DriverDocument d) =>
        find.byKey(AuthWidgetKeys.vehicleDetailsDocumentErrorText(d));
    for (final d in DriverDocument.values) {
      expect(error(d), findsNothing, reason: d.name);
    }
    final button = find.byKey(AuthWidgetKeys.vehicleDetailsContinueButton);
    final make = find.byKey(AuthWidgetKeys.vehicleDetailsVehicleMakeField);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    expect(make.hitTestable(), findsNothing);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(make.hitTestable(), findsOneWidget);
    for (final d in DriverDocument.values) {
      expect(
        error(d),
        d.isRequired && !d.isPickedOnSignUp ? findsOneWidget : findsNothing,
        reason: d.name,
      );
    }

    // Fields fixed: the next submit scrolls to the first missing card.
    await tester.enterText(make, 'Toyota');
    await tester.enterText(
      find.byKey(AuthWidgetKeys.vehicleDetailsPlateNumberField),
      '7ABC123',
    );
    // Let the focused field finish scrolling itself into view first.
    await tester.pumpAndSettle();
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(error(DriverDocument.idCardInsurance).hitTestable(), findsOneWidget);
  });

  testWidgets('Vehicle details: ticking the airport permit shows its card', (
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
    final tile = AuthWidgetKeys.vehicleDetailsDocumentTile(
      DriverDocument.airportImage,
    );
    expect(find.byKey(tile), findsNothing);
    final checkbox = find.byKey(
      AuthWidgetKeys.vehicleDetailsAirportPermitCheckbox,
    );
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    expect(find.byKey(tile), findsOneWidget);
  });

  testWidgets('Login: empty submit shows validation errors and calls nothing', (
    tester,
  ) async {
    final repo = await setUpAuthScreens();
    await tester.pumpWidget(authApp(const LoginScreen()));
    // Debug builds prefill the test login; clear it.
    await tester.enterText(find.byKey(AuthWidgetKeys.loginEmailField), '');
    await tester.enterText(find.byKey(AuthWidgetKeys.loginPasswordField), '');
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
