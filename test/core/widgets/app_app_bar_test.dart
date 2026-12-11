import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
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
    expect(tester.getSize(find.byType(AppBar)).height, AppSizes.appBarHeight);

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

  for (final scale in [2.0, 3.1]) {
    testWidgets('tab bar (centred title) is shorter and fits text at $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppLightTheme.theme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
            appBar: AppAppBar(
              title: 'Earnings',
              centerTitle: true,
              actions: [AppTextLink(text: 'Filter', onTap: () {})],
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(AppBar)).height,
        AppSizes.tabAppBarHeight,
      );
      // A text line taller than its box is cut off without an exception.
      for (final text in ['Earnings', 'Filter']) {
        final line = tester.renderObject<RenderParagraph>(find.text(text));
        expect(
          line.size.height,
          line.getMaxIntrinsicHeight(line.size.width),
          reason: text,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}

void unawaitedPush(NavigatorState navigator) => navigator.push<void>(
  MaterialPageRoute(
    builder: (_) => const Scaffold(appBar: AppAppBar(title: 'Trip Details')),
  ),
);
