import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('bottom action is pinned below the body', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: const AppScaffold(
          scrollable: true,
          body: Text('Body'),
          bottomAction: Text('Action'),
        ),
      ),
    );
    final screen = tester.getSize(find.byType(Scaffold));
    expect(
      tester.getTopLeft(find.text('Body')).dx,
      AppSpacing.screenHorizontal,
    );
    expect(
      tester.getBottomLeft(find.text('Action')).dy,
      greaterThan(screen.height * 0.9),
    );
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
