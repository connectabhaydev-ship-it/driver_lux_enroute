import 'package:dartz/dartz.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/resend_otp_param.dart';
import 'package:driver_lux_enroute/features/settings/presentation/screens/driver_details_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';

/// Contact-change codes are "sent" without a network.
class _ContactAuthRepository extends RecordingAuthRepository {
  @override
  Future<Either<Exception, String>> requestContactChangeOtp(
    ResendOtpParams params,
  ) async => const Right('Code sent');
}

void main() {
  setUp(() async => setUpAuthScreens(_ContactAuthRepository()));
  tearDown(getIt.reset);

  testWidgets('Driver Details SettingsWidgetKeys are wired (view mode)', (
    tester,
  ) async {
    await tester.pumpWidget(authApp(const DriverDetailsScreen()));
    await tester.pumpAndSettle();
    for (final key in [
      SettingsWidgetKeys.driverDetailsPage,
      SettingsWidgetKeys.driverDetailsEditButton,
      SettingsWidgetKeys.driverDetailsPhotoImage,
      SettingsWidgetKeys.driverDetailsNameField,
      SettingsWidgetKeys.driverDetailsEmailField,
      SettingsWidgetKeys.driverDetailsPhoneField,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    for (final key in [
      SettingsWidgetKeys.editDriverDetailsSaveButton,
      SettingsWidgetKeys.editDriverDetailsEmailChangeButton,
      SettingsWidgetKeys.editDriverDetailsPhoneChangeButton,
      CommonWidgetKeys.avatarEditButton,
    ]) {
      expect(find.byKey(key), findsNothing, reason: '$key');
    }
  });

  testWidgets('Driver Details SettingsWidgetKeys are wired (edit mode)', (
    tester,
  ) async {
    await tester.pumpWidget(authApp(const DriverDetailsScreen(editing: true)));
    await tester.pumpAndSettle();
    for (final key in [
      SettingsWidgetKeys.editDriverDetailsPage,
      SettingsWidgetKeys.editDriverDetailsSaveButton,
      SettingsWidgetKeys.editDriverDetailsEmailChangeButton,
      SettingsWidgetKeys.editDriverDetailsPhoneChangeButton,
      SettingsWidgetKeys.driverDetailsPhotoImage,
      SettingsWidgetKeys.driverDetailsNameField,
      CommonWidgetKeys.avatarEditButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(
      find.byKey(SettingsWidgetKeys.driverDetailsEditButton),
      findsNothing,
    );
  });

  testWidgets('Save Changes is disabled until the name changes', (
    tester,
  ) async {
    await tester.pumpWidget(authApp(const DriverDetailsScreen(editing: true)));
    await tester.pumpAndSettle();
    AppButton save() => tester.widget<AppButton>(
      find.byKey(SettingsWidgetKeys.editDriverDetailsSaveButton),
    );
    expect(save().onPressed, isNull);
    await tester.enterText(
      find.byKey(SettingsWidgetKeys.driverDetailsNameField),
      'New Name',
    );
    await tester.pump();
    expect(save().onPressed, isNotNull);
  });

  Future<void> openDialog(WidgetTester tester, Key changeButton) async {
    await tester.pumpWidget(authApp(const DriverDetailsScreen(editing: true)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(changeButton));
    await tester.pumpAndSettle();
    expect(find.byKey(SettingsWidgetKeys.changeContactDialog), findsOneWidget);
  }

  testWidgets('Change email dialog keys are wired (email → code)', (
    tester,
  ) async {
    await openDialog(
      tester,
      SettingsWidgetKeys.editDriverDetailsEmailChangeButton,
    );
    for (final key in [
      SettingsWidgetKeys.changeContactEmailField,
      SettingsWidgetKeys.changeContactSendCodeButton,
      SettingsWidgetKeys.changeContactCloseButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    await tester.enterText(
      find.byKey(SettingsWidgetKeys.changeContactEmailField),
      'new@example.com',
    );
    await tester.tap(
      find.byKey(SettingsWidgetKeys.changeContactSendCodeButton),
    );
    await tester.pumpAndSettle();
    for (final key in [
      SettingsWidgetKeys.changeContactOtpField,
      SettingsWidgetKeys.changeContactVerifyButton,
      SettingsWidgetKeys.changeContactEditNumberLink,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('Change phone dialog keys are wired (number → code)', (
    tester,
  ) async {
    await openDialog(
      tester,
      SettingsWidgetKeys.editDriverDetailsPhoneChangeButton,
    );
    await tester.enterText(
      find.byKey(SettingsWidgetKeys.changeContactPhoneField),
      '5551234567',
    );
    await tester.tap(
      find.byKey(SettingsWidgetKeys.changeContactSendCodeButton),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(SettingsWidgetKeys.changeContactOtpField),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(SettingsWidgetKeys.changeContactEditNumberLink),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(SettingsWidgetKeys.changeContactPhoneField),
      findsOneWidget,
    );
  });
}
