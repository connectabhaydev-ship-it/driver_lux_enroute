import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/generated/assets.gen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('fallback without photo, badge shown, size from token', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(
          body: Center(
            child: AppAvatar(
              badge: const SizedBox.square(
                key: ValueKey<String>('badge'),
                dimension: 24,
              ),
              onTap: () => taps++,
            ),
          ),
        ),
      ),
    );
    final fallback = tester.widget<UniversalImage>(find.byType(UniversalImage));
    expect(fallback.path, Assets.svgs.defaultAvatar.path);
    expect(find.byKey(const ValueKey<String>('badge')), findsOneWidget);
    expect(tester.getSize(find.byType(ClipRRect)).width, AppSizes.avatarXl);
    await tester.tap(find.byType(AppAvatar));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('onEdit shows the edit badge and calls back', (tester) async {
    var edits = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(child: AppAvatar(onEdit: () => edits++)),
        ),
      ),
    );
    await tester.tap(find.byKey(CommonWidgetKeys.avatarEditButton));
    await tester.pumpAndSettle();
    expect(edits, 1);
  });
}
