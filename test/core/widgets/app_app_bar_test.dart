import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('back button only when the route can pop; pops on tap', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: const Scaffold(appBar: AppAppBar(title: 'Home')),
      ),
    );
    expect(find.byKey(CommonWidgetKeys.backButton), findsNothing);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaitedPush(navigator);
    await tester.pumpAndSettle();
    expect(find.text('Trip Details'), findsOneWidget);
    expect(find.byKey(CommonWidgetKeys.backButton), findsOneWidget);

    await tester.tap(find.byKey(CommonWidgetKeys.backButton));
    await tester.pumpAndSettle();
    expect(find.text('Trip Details'), findsNothing);
  });

  testWidgets('subtitle line fits the Poppins glyphs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: const Scaffold(
          appBar: AppAppBar(title: 'Alex', subtitle: 'Online'),
        ),
      ),
    );
    // Poppins ascent + descent = 1.4 em; a shorter line is cropped.
    expect(
      tester.widget<Text>(find.text('Online')).style?.height,
      greaterThanOrEqualTo(1.4),
    );
    expect(tester.takeException(), isNull);
  });
}

void unawaitedPush(NavigatorState navigator) => navigator.push<void>(
  MaterialPageRoute(
    builder: (_) => const Scaffold(appBar: AppAppBar(title: 'Trip Details')),
  ),
);
