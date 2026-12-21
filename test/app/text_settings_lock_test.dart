import 'package:driver_lux_enroute/app/app.dart';
import 'package:driver_lux_enroute/app/text_settings_lock.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

const _text = Text(
  'Home',
  textDirection: TextDirection.ltr,
  style: TextStyle(fontWeight: AppFonts.regular),
);

RichText _rendered(WidgetTester tester) =>
    tester.widget<RichText>(find.byType(RichText));

void main() {
  for (final phoneScale in [0.8, 1.0, 1.1, 2.0]) {
    testWidgets('text stays at the design size at phone scale $phoneScale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = phoneScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(const TextSettingsLock(child: _text));
      expect(_rendered(tester).textScaler.scale(100), closeTo(100, 0.1));
    });
  }

  testWidgets("the phone's bold text setting doesn't change the weight", (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(boldText: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    // Without the lock the setting does apply.
    await tester.pumpWidget(_text);
    expect(_rendered(tester).text.style?.fontWeight, AppFonts.bold);

    await tester.pumpWidget(const TextSettingsLock(child: _text));
    expect(_rendered(tester).text.style?.fontWeight, AppFonts.regular);
  });

  testWidgets('App is wrapped in the lock, above the toasts', (tester) async {
    late Widget root;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          root = const App().build(context);
          return const SizedBox.shrink();
        },
      ),
    );
    expect(root, isA<TextSettingsLock>());
    expect((root as TextSettingsLock).child, isA<MultiBlocProvider>());
  });
}
