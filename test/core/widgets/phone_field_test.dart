import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/validators/app_validators.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<ValueNotifier<CountryPhoneMetadata>> _pump(
  WidgetTester tester, {
  required bool pickerEnabled,
}) async {
  final country = ValueNotifier(CountryPhones.defaultCountry);
  addTearDown(country.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppLightTheme.theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: PhoneField(country: country, countryPickerEnabled: pickerEnabled),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return country;
}

void main() {
  test('default country is the United States (+1)', () {
    expect(CountryPhones.defaultCountry.isoCode, 'US');
    expect(
      CountryPhones.defaultCountry.fullNumber('5551234567'),
      '+15551234567',
    );
  });

  test('split finds the country of a stored number', () {
    final us = CountryPhones.split('+15551234567');
    expect(us.country.isoCode, 'US');
    expect(us.nationalNumber, '5551234567');
    expect(CountryPhones.split('+919876543210').country.isoCode, 'IN');
    expect(CountryPhones.split(null).country, CountryPhones.defaultCountry);
  });

  test('search matches name and dial code', () {
    expect(CountryPhones.search('india').first.isoCode, 'IN');
    expect(CountryPhones.search('+44').map((c) => c.isoCode), contains('GB'));
  });

  test('mobileFor checks length and leading digits', () {
    final us = AppValidators.mobileFor(CountryPhones.defaultCountry);
    expect(us('5551234567'), isNull);
    expect(us('555123'), isNotNull);
    expect(us('1551234567'), isNotNull);
  });

  testWidgets('picker enabled: tap opens the sheet and picks a country', (
    tester,
  ) async {
    final country = await _pump(tester, pickerEnabled: true);
    expect(find.text('+1'), findsOneWidget);

    await tester.tap(find.byKey(CommonWidgetKeys.phoneFieldCountryCodeButton));
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.countryPickerSheet), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(CommonWidgetKeys.countryPickerSearchField),
        matching: find.byType(EditableText),
      ),
      'india',
    );
    await tester.pump();
    await tester.tap(find.byKey(CommonWidgetKeys.countryPickerItem('IN')));
    await tester.pumpAndSettle();

    expect(country.value.isoCode, 'IN');
    expect(find.text('+91'), findsOneWidget);
  });

  testWidgets('country prefix starts at the field inset', (tester) async {
    await _pump(tester, pickerEnabled: false);
    final flag = find.text(CountryPhones.defaultCountry.flagEmoji);
    expect(
      tester.getRect(flag).left -
          tester.getRect(find.byType(InputDecorator)).left,
      AppSpacing.inputHorizontal,
    );
  });

  testWidgets('picker disabled (production): tap does nothing', (tester) async {
    await _pump(tester, pickerEnabled: false);
    await tester.tap(find.byKey(CommonWidgetKeys.phoneFieldCountryCodeButton));
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.countryPickerSheet), findsNothing);
    expect(find.text('+1'), findsOneWidget);
  });
}
