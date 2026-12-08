import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppLightTheme.theme,
      home: Scaffold(body: child),
    ),
  );

  testWidgets('sizes come from tokens; colour defaults to primary', (
    tester,
  ) async {
    for (final size in AppLoadingSize.values) {
      await pump(tester, Center(child: AppLoadingIndicator(size: size)));
      expect(
        tester.getSize(find.byType(AppLoadingIndicator)).width,
        size.dimension,
      );
    }
    final spinner = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(spinner.color, AppColors.black);
  });

  testWidgets('page variant is large and centred', (tester) async {
    await pump(tester, const AppLoadingIndicator.page());
    expect(find.byType(Center), findsWidgets);
    final box = tester.getRect(find.byType(CircularProgressIndicator));
    expect(box.width, AppSizes.progressIndicatorLg);
    expect(box.center, tester.getRect(find.byType(Scaffold)).center);
  });
}
