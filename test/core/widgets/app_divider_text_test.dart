import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('with and without lines', (tester) async {
    Future<void> pump(Widget w) => tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(body: w),
      ),
    );
    await pump(const AppDividerText(text: 'or continue with'));
    expect(find.byType(Divider), findsNWidgets(2));
    await pump(const AppDividerText(text: 'OR', showLines: false));
    expect(find.byType(Divider), findsNothing);
    expect(find.text('OR'), findsOneWidget);
  });
}
