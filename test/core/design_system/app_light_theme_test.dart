import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final theme = AppLightTheme.theme;

  test('palette matches the stylesheet', () {
    expect(AppColors.black, const Color(0xFF0F0F0F));
    expect(AppColors.green, const Color(0xFF34C759));
    expect(AppColors.lightGray, const Color(0xFFF7F7F7));
    expect(AppColors.yellow, const Color(0xFFFBBB00));
    expect(AppColors.red, const Color(0xFFFF383C));
    expect(AppColors.white, const Color(0xFFFFFFFF));
  });

  test('colour roles map to the palette', () {
    final c = theme.colorScheme;
    expect(c.primary, AppColors.black);
    expect(c.error, AppColors.red);
    expect(c.surface, AppColors.white);
    expect(c.surfaceContainerHighest, AppColors.lightGray);
    expect(theme.scaffoldBackgroundColor, AppColors.white);
  });

  test('text roles use the stylesheet typography in Poppins', () {
    final t = theme.textTheme;
    void expectStyle(TextStyle? s, double size, FontWeight weight) {
      expect(s?.fontFamily, 'Poppins');
      expect(s?.fontSize, size);
      expect(s?.fontWeight, weight);
      expect(s?.letterSpacing, 0);
      expect(s?.color, AppColors.black);
    }

    expectStyle(t.headlineLarge, 32, FontWeight.w500); // Heading 1
    expectStyle(t.headlineSmall, 24, FontWeight.w600); // Heading 2
    expectStyle(t.titleLarge, 18, FontWeight.w500); // Large Text
    expectStyle(t.bodyMedium, 14, FontWeight.w400); // Body
    expectStyle(t.bodyLarge, 14, FontWeight.w400); // Body (text fields)
    expectStyle(t.labelLarge, 14, FontWeight.w500); // Small Text (buttons)
    expect(t.bodySmall?.fontFamily, 'Poppins'); // undefined roles still Poppins
  });

  testWidgets(
    'a FilledButton renders with the primary colour and Small Text style',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: FilledButton(onPressed: () {}, child: const Text('Book')),
          ),
        ),
      );
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );
      expect(material.color, AppColors.black);
      final text = tester.widget<Text>(find.text('Book'));
      final style = DefaultTextStyle.of(tester.element(find.text('Book'))).style
          .merge(text.style);
      expect(style.fontSize, 14);
      expect(style.fontWeight, FontWeight.w500);
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        greaterThanOrEqualTo(48),
      );
    },
  );
}
