import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/generated/assets.gen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('logo leads; active tab is white; tapping reports the index', (
    tester,
  ) async {
    int? tapped;
    const logo = SizedBox.square(dimension: AppSizes.iconMd);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            leading: logo,
            currentIndex: 0,
            onTap: (i) => tapped = i,
            items: [
              AppNavItem(
                icon: Assets.svgs.bookRide,
                label: 'Rides',
                id: 'rides',
              ),
              AppNavItem(
                icon: Assets.svgs.settings,
                label: 'Settings',
                id: 'settings',
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.byWidget(logo), findsOneWidget);

    Color? icon(String id) => tester
        .widget<UniversalImage>(
          find.descendant(
            of: find.byKey(CommonWidgetKeys.bottomNavTab(id)),
            matching: find.byType(UniversalImage),
          ),
        )
        .color;
    expect(icon('rides'), AppColors.white);
    expect(
      icon('settings'),
      AppColors.white.withValues(alpha: AppOpacity.inactiveNavIcon),
    );

    // Equal slots, equal square icons.
    Size size(Finder f) => tester.getSize(f);
    final rides = find.byKey(CommonWidgetKeys.bottomNavTab('rides'));
    final settings = find.byKey(CommonWidgetKeys.bottomNavTab('settings'));
    expect(size(rides), size(settings));
    for (final img in tester.widgetList<UniversalImage>(
      find.byType(UniversalImage),
    )) {
      expect(img.width, AppSizes.navIcon);
      expect(img.height, AppSizes.navIcon);
    }

    // The whole slot is tappable, not only the icon.
    await tester.tapAt(tester.getTopLeft(settings) + const Offset(1, 1));
    await tester.pumpAndSettle();
    expect(tapped, 1);
  });
}
