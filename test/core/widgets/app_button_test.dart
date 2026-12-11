import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget button) => tester.pumpWidget(
  MaterialApp(
    theme: AppLightTheme.theme,
    home: Scaffold(body: Center(child: button)),
  ),
);

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<Container>(
              find
                  .descendant(
                    of: find.byType(AppButton),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

void main() {
  testWidgets('variants use the stylesheet colours', (tester) async {
    await _pump(tester, AppButton.primary(label: 'Login', onPressed: () {}));
    expect(_decoration(tester).color, AppColors.black);
    expect(
      tester.widget<Text>(find.text('Login')).style?.color,
      AppColors.white,
    );

    await _pump(
      tester,
      AppButton.destructive(label: 'Cancel Ride', onPressed: () {}),
    );
    expect(_decoration(tester).color, AppColors.red);

    await _pump(tester, AppButton.secondary(label: 'Google', onPressed: () {}));
    expect(_decoration(tester).color, AppColors.lightGray);
    expect(_decoration(tester).border, isNotNull);
    expect(
      tester.widget<Text>(find.text('Google')).style?.color,
      AppColors.black,
    );
  });

  testWidgets('is a pill, full width by default', (tester) async {
    await _pump(tester, AppButton.primary(label: 'Login', onPressed: () {}));
    final size = tester.getSize(find.byType(AppButton));
    expect(size.height, AppSizes.buttonHeight);
    expect(size.width, tester.getSize(find.byType(Scaffold)).width);
    expect(_decoration(tester).borderRadius, AppRadius.button);
  });

  testWidgets('taps call onPressed; disabled and loading do not', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      AppButton.primary(label: 'Login', onPressed: () => taps++),
    );
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();
    expect(taps, 1);

    await _pump(
      tester,
      AppButton.primary(
        label: 'Login',
        onPressed: () => taps++,
        isLoading: true,
      ),
    );
    await tester.pump(AppMotion.fast);
    expect(find.byType(AppLoadingIndicator), findsOneWidget);
    await tester.tap(find.byType(AppButton));
    await tester.pump(AppMotion.fast);
    expect(taps, 1);

    await _pump(
      tester,
      const AppButton.primary(label: 'Login', onPressed: null),
    );
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('shows a provided leading icon', (tester) async {
    await _pump(
      tester,
      AppButton.secondary(
        label: 'Continue with email',
        icon: const SizedBox(key: ValueKey<String>('asset')),
        onPressed: () {},
      ),
    );
    expect(find.byKey(const ValueKey<String>('asset')), findsOneWidget);
    expect(find.text('Continue with email'), findsOneWidget);
  });

  testWidgets('reads as one button with its label', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, AppButton.primary(label: 'Login', onPressed: () {}));
    expect(
      tester.getSemantics(find.byType(MergeSemantics)),
      isSemantics(
        label: 'Login',
        isButton: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('every variant uses the one buttonHeight', (tester) async {
    for (final button in [
      AppButton.primary(label: 'Login', onPressed: () {}),
      AppButton.secondary(label: 'Google', onPressed: () {}),
      AppButton.destructive(label: 'Reject', onPressed: () {}),
      AppButton.success(label: 'Accept', onPressed: () {}),
    ]) {
      await _pump(tester, button);
      expect(
        tester.getSize(find.byType(AppButton)).height,
        AppSizes.buttonHeight,
      );
    }
  });

  testWidgets('grows for larger text, and keeps its size while loading', (
    tester,
  ) async {
    Future<Size> pumpAt(double scale, {bool isLoading = false}) async {
      await _pump(
        tester,
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: AppButton.primary(
            label: 'Login',
            onPressed: () {},
            isLoading: isLoading,
          ),
        ),
      );
      await tester.pump(AppMotion.slow);
      return tester.getSize(find.byType(AppButton));
    }

    expect((await pumpAt(1.3)).height, AppSizes.buttonHeight);
    for (final scale in [1.7, 2.0, 3.0]) {
      final size = await pumpAt(scale);
      // A line taller than its box is cut off without an exception.
      final line = tester.renderObject<RenderParagraph>(find.text('Login'));
      expect(line.size.height, line.getMaxIntrinsicHeight(line.size.width));
      expect(size.height, greaterThanOrEqualTo(line.size.height));
      expect(await pumpAt(scale, isLoading: true), size);
    }
  });
}
