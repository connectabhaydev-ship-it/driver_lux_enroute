import 'package:dartz/dartz.dart';
import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/settings/presentation/screens/change_password_screen.dart';
import 'package:driver_lux_enroute/features/settings/presentation/screens/settings_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';

/// Answers the Settings actions; anything else still throws.
class _SettingsAuthRepository extends RecordingAuthRepository {
  @override
  Future<Either<Exception, void>> logout() async {
    calls.add('logout');
    return const Right(null);
  }

  @override
  Future<Either<Exception, String>> deleteAccount() async {
    calls.add('deleteAccount');
    return const Right('');
  }
}

void main() {
  late _SettingsAuthRepository repo;

  setUp(() async {
    repo = _SettingsAuthRepository();
    await setUpAuthScreens(repo);
  });
  tearDown(getIt.reset);

  testWidgets('SettingsWidgetKeys are wired', (tester) async {
    await tester.pumpWidget(authApp(const SettingsScreen()));
    await tester.pumpAndSettle();
    for (final key in [
      SettingsWidgetKeys.page,
      SettingsWidgetKeys.scrollView,
      SettingsWidgetKeys.avatarImage,
      SettingsWidgetKeys.nameText,
      SettingsWidgetKeys.emailText,
      SettingsWidgetKeys.driverDetailsTile,
      SettingsWidgetKeys.vehicleDetailsTile,
      // Messages inbox is muted until the next phase.
      if (AppConstants.messagesInboxEnabled) ...[
        SettingsWidgetKeys.messagesTile,
        SettingsWidgetKeys.messagesUnreadBadge,
      ],
      SettingsWidgetKeys.changePasswordTile,
      SettingsWidgetKeys.disclaimerTile,
      SettingsWidgetKeys.termsTile,
      SettingsWidgetKeys.privacyPolicyTile,
      SettingsWidgetKeys.refundPolicyTile,
      SettingsWidgetKeys.copyrightTile,
      SettingsWidgetKeys.helpTile,
      SettingsWidgetKeys.deleteAccountTile,
      SettingsWidgetKeys.logoutButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text('Test Driver'), findsOneWidget);
  });

  testWidgets('Change password keys are wired', (tester) async {
    await tester.pumpWidget(authApp(const ChangePasswordScreen()));
    await tester.pumpAndSettle();
    for (final key in [
      SettingsWidgetKeys.changePasswordPage,
      SettingsWidgetKeys.changePasswordCurrentField,
      SettingsWidgetKeys.changePasswordCurrentToggle,
      SettingsWidgetKeys.changePasswordNewField,
      SettingsWidgetKeys.changePasswordNewToggle,
      SettingsWidgetKeys.changePasswordConfirmField,
      SettingsWidgetKeys.changePasswordConfirmToggle,
      SettingsWidgetKeys.changePasswordSaveButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('Logout and Delete Account confirm before calling', (
    tester,
  ) async {
    await tester.pumpWidget(authApp(const SettingsScreen()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(SettingsWidgetKeys.logoutButton));
    await tester.tap(find.byKey(SettingsWidgetKeys.logoutButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CommonWidgetKeys.dialogConfirmButton));
    await tester.pumpAndSettle();
    expect(repo.calls, contains('logout'));

    await tester.ensureVisible(
      find.byKey(SettingsWidgetKeys.deleteAccountTile),
    );
    await tester.tap(find.byKey(SettingsWidgetKeys.deleteAccountTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CommonWidgetKeys.dialogCancelButton));
    await tester.pumpAndSettle();
    expect(repo.calls, isNot(contains('deleteAccount')));

    await tester.ensureVisible(
      find.byKey(SettingsWidgetKeys.deleteAccountTile),
    );
    await tester.tap(find.byKey(SettingsWidgetKeys.deleteAccountTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CommonWidgetKeys.dialogConfirmButton));
    await tester.pumpAndSettle();
    expect(repo.calls, contains('deleteAccount'));
  });
}
