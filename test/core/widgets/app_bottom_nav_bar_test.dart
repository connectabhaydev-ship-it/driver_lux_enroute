import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/generated/assets.gen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('active tab is yellow; tapping reports the index', (
    tester,
  ) async {
    int? tapped;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: 0,
            onTap: (i) => tapped = i,
            items: [
              AppNavItem(icon: Assets.svgs.home, label: 'Home', id: 'home'),
              AppNavItem(
                icon: Assets.svgs.profile,
                label: 'Profile',
                id: 'profile',
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Home')).style?.color,
      AppColors.yellow,
    );
    expect(
      tester.widget<Text>(find.text('Profile')).style?.color,
      AppColors.black,
    );
    await tester.tap(find.byKey(CommonWidgetKeys.bottomNavTab('profile')));
    await tester.pumpAndSettle();
    expect(tapped, 1);
  });
}
