import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget home) => MaterialApp(
  theme: AppLightTheme.theme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  testWidgets('CommonWidgetKeys are wired: Web page (not a web URL)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const AppWebViewScreen(
          args: WebPageArgs(title: 'Terms', url: 'mailto:a@b.co'),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(CommonWidgetKeys.webPagePage), findsOneWidget);
    expect(find.byKey(CommonWidgetKeys.webPageErrorState), findsOneWidget);
    // Nothing to retry for a URL that is not a web page.
    expect(find.byKey(CommonWidgetKeys.webPageRetryButton), findsNothing);
  });

  testWidgets('CommonWidgetKeys are wired: Image viewer', (tester) async {
    await tester.pumpWidget(
      _app(
        const ImageViewerScreen(
          args: ImageViewerArgs(
            path: '/missing/photo.jpg',
            sourceType: ImageSourceType.file,
          ),
        ),
      ),
    );
    await tester.pump();
    for (final key in const [
      CommonWidgetKeys.imageViewerPage,
      CommonWidgetKeys.imageViewerImage,
    ]) {
      expect(find.byKey(key), findsOneWidget);
    }
  });
}
