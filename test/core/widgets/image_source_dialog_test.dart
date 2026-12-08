import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final navigatorKey = GlobalKey<NavigatorState>();

  /// Opens the dialog, taps [key] and returns what the dialog returned.
  Future<ImagePickSource?> pick(WidgetTester tester, Key key) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        navigatorKey: navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(),
      ),
    );
    final result = ImageSourceDialog.show(navigatorKey.currentContext!);
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.imageSourceDialog), findsOneWidget);
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.imageSourceDialog), findsNothing);
    return result;
  }

  testWidgets('camera button returns camera', (tester) async {
    expect(
      await pick(tester, CommonWidgetKeys.imageSourceCameraButton),
      ImagePickSource.camera,
    );
  });

  testWidgets('gallery button returns gallery', (tester) async {
    expect(
      await pick(tester, CommonWidgetKeys.imageSourceGalleryButton),
      ImagePickSource.gallery,
    );
  });

  testWidgets('close returns null', (tester) async {
    expect(await pick(tester, CommonWidgetKeys.closeButton), isNull);
  });
}
