import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppLightTheme.theme,
    home: Scaffold(body: Center(child: child)),
  ),
);

Color? _borderColor(WidgetTester tester) {
  final box = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
  return ((box.decoration! as BoxDecoration).border! as Border).top.color;
}

void main() {
  testWidgets('off: light outline, no fill; on: black outline + fill', (
    tester,
  ) async {
    await _pump(tester, AppCheckbox(value: false, onChanged: (_) {}));
    expect(_borderColor(tester), AppLightTheme.colorScheme.outlineVariant);
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      0,
    );

    await _pump(tester, AppCheckbox(value: true, onChanged: (_) {}));
    await tester.pumpAndSettle();
    expect(_borderColor(tester), AppColors.black);
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      1,
    );
  });

  testWidgets('tapping the box or label toggles; disabled does not', (
    tester,
  ) async {
    bool? changed;
    await _pump(
      tester,
      AppCheckbox(
        value: false,
        onChanged: (v) => changed = v,
        label: 'Remember me',
      ),
    );
    await tester.tap(find.text('Remember me'));
    await tester.pumpAndSettle();
    expect(changed, isTrue);
    expect(
      tester.getSize(find.byType(AppCheckbox)).height,
      greaterThanOrEqualTo(AppSizes.minTouchTarget),
    );

    changed = null;
    await _pump(
      tester,
      const AppCheckbox(value: false, onChanged: null, label: 'Remember me'),
    );
    await tester.tap(find.text('Remember me'));
    await tester.pumpAndSettle();
    expect(changed, isNull);
  });

  testWidgets('screen readers get the checked state and label', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      AppCheckbox(value: true, onChanged: (_) {}, label: 'Remember me'),
    );
    expect(
      tester.getSemantics(find.byType(MergeSemantics)),
      isSemantics(
        label: 'Remember me',
        hasCheckedState: true,
        isChecked: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });
}
