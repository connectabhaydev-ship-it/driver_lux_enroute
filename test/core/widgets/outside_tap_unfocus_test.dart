import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolling keeps the keyboard open; a tap outside the field closes it.
void main() {
  late FocusNode focus;
  late TextEditingController controller;

  setUp(() {
    focus = FocusNode();
    controller = TextEditingController();
  });
  tearDown(() {
    focus.dispose();
    controller.dispose();
  });

  final fields = <String, Widget Function()>{
    'CustomFormField': () => CustomFormField(focusNode: focus),
    'OtpField': () =>
        OtpField(controller: controller, focusNode: focus, autofocus: false),
  };

  for (final MapEntry(key: name, value: field) in fields.entries) {
    testWidgets(name, (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppLightTheme.theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppScaffold(
            scrollable: true,
            body: Column(children: [field(), const SizedBox(height: 1500)]),
          ),
        ),
      );
      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);

      const outside = Offset(200, 400);
      await tester.dragFrom(outside, const Offset(0, -60));
      await tester.pumpAndSettle();
      final scroll = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(scroll.position.pixels, greaterThan(0));
      expect(focus.hasFocus, isTrue);

      await tester.tapAt(outside);
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isFalse);
    });
  }
}
