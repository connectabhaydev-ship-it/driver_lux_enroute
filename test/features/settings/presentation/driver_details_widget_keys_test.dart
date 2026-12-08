import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/settings/presentation/screens/driver_details_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';

void main() {
  setUp(() async => setUpAuthScreens(RecordingAuthRepository()));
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
    expect(
      find.byKey(SettingsWidgetKeys.editDriverDetailsSaveButton),
      findsNothing,
    );
  });

  testWidgets('Driver Details SettingsWidgetKeys are wired (edit mode)', (
    tester,
  ) async {
    await tester.pumpWidget(authApp(const DriverDetailsScreen(editing: true)));
    await tester.pumpAndSettle();
    for (final key in [
      SettingsWidgetKeys.editDriverDetailsPage,
      SettingsWidgetKeys.editDriverDetailsSaveButton,
      SettingsWidgetKeys.driverDetailsPhotoImage,
      SettingsWidgetKeys.driverDetailsNameField,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(
      find.byKey(SettingsWidgetKeys.driverDetailsEditButton),
      findsNothing,
    );
  });
}
