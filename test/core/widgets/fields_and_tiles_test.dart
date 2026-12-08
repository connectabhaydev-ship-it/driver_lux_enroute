import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppLightTheme.theme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Form(child: ListView(children: [child])),
    ),
  ),
);

void main() {
  testWidgets('PhoneField: label, phone keyboard, digits only, validation', (
    tester,
  ) async {
    await _pump(
      tester,
      PhoneField(
        country: ValueNotifier(CountryPhones.defaultCountry),
        countryPickerEnabled: false,
      ),
    );
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).keyboardType,
      TextInputType.phone,
    );
    await tester.enterText(find.byType(TextFormField), '98a76');
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      '9876',
    );
    expect(tester.state<FormState>(find.byType(Form)).validate(), isFalse);
  });

  testWidgets('AppSelectField shows hint or value, taps, validates', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      AppSelectField(
        hintText: 'Select Hours',
        onTap: () => taps++,
        validator: (v) => v == null ? 'Required' : null,
      ),
    );
    expect(find.text('Select Hours'), findsOneWidget);
    await tester.tap(find.byType(AppSelectField));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.state<FormState>(find.byType(Form)).validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);

    await _pump(
      tester,
      AppSelectField(hintText: 'Select Hours', value: '3 hours', onTap: () {}),
    );
    expect(find.text('3 hours'), findsOneWidget);
  });

  testWidgets('AppTile: title, subtitle, leading, trailing, tap', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      AppTile(
        leading: const SizedBox(key: ValueKey<String>('pin')),
        title: 'Home',
        subtitle: '89 E 42nd Street, New York',
        trailing: const SizedBox(key: ValueKey<String>('trailing')),
        onTap: () => taps++,
      ),
    );
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('89 E 42nd Street, New York'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('pin')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('trailing')), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
