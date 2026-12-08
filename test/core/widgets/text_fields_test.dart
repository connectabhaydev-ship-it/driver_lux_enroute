import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppLightTheme.theme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Form(child: Column(children: [child])),
    ),
  ),
);

EditableText _editable(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText));

void main() {
  testWidgets('fields are ${AppSizes.inputHeight} high by default', (
    tester,
  ) async {
    for (final field in <Widget>[
      const EmailField(),
      const PasswordField(),
      PhoneField(
        country: ValueNotifier(CountryPhones.defaultCountry),
        countryPickerEnabled: false,
      ),
      AppSelectField(onTap: () {}),
    ]) {
      await _pump(tester, field);
      expect(
        tester.getSize(find.byType(InputDecorator)).height,
        AppSizes.inputHeight,
        reason: field.runtimeType.toString(),
      );
    }
  });

  testWidgets('EmailField: label, hint, email keyboard, validation', (
    tester,
  ) async {
    await _pump(tester, const EmailField());
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(_editable(tester).keyboardType, TextInputType.emailAddress);

    await tester.enterText(find.byType(TextFormField), 'bad');
    final form = tester.state<FormState>(find.byType(Form));
    expect(form.validate(), isFalse);
    await tester.pump();
    expect(find.text('Please enter a valid email address'), findsOneWidget);
  });

  testWidgets('PasswordField hides text and the eye toggles it', (
    tester,
  ) async {
    await _pump(tester, const PasswordField());
    expect(_editable(tester).obscureText, isTrue);

    await tester.tap(find.byKey(CommonWidgetKeys.passwordVisibilityToggle));
    await tester.pumpAndSettle();
    expect(_editable(tester).obscureText, isFalse);

    await tester.tap(find.byKey(CommonWidgetKeys.passwordVisibilityToggle));
    await tester.pumpAndSettle();
    expect(_editable(tester).obscureText, isTrue);
  });

  testWidgets('nextFocusNode: action is next and submit moves focus', (
    tester,
  ) async {
    final email = FocusNode();
    final password = FocusNode();
    addTearDown(email.dispose);
    addTearDown(password.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Column(
            children: [
              EmailField(focusNode: email, nextFocusNode: password),
              PasswordField(focusNode: password),
            ],
          ),
        ),
      ),
    );
    final fields = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .toList();
    expect(fields.first.textInputAction, TextInputAction.next);
    expect(fields.last.textInputAction, TextInputAction.done);

    email.requestFocus();
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(password.hasFocus, isTrue);
  });

  testWidgets(
    'PasswordField.confirm: confirm label and must match the password',
    (tester) async {
      final password = TextEditingController(text: 'Passw0rd!');
      final confirm = TextEditingController();
      addTearDown(password.dispose);
      addTearDown(confirm.dispose);
      await _pump(
        tester,
        PasswordField.confirm(
          passwordController: password,
          controller: confirm,
        ),
      );
      expect(find.text('Re-enter your password'), findsOneWidget);

      final form = tester.state<FormState>(find.byType(Form));
      confirm.text = 'other';
      expect(form.validate(), isFalse);
      await tester.pump();
      expect(find.text('Passwords do not match'), findsOneWidget);

      confirm.text = 'Passw0rd!';
      expect(form.validate(), isTrue);
    },
  );

  testWidgets('FieldTitle is a separate title with the gap below', (
    tester,
  ) async {
    await _pump(tester, const FieldTitle('Email address'));
    final style = tester.widget<Text>(find.text('Email address')).style;
    expect(style?.fontSize, 14);
    expect(style?.fontWeight, FontWeight.w400);
    expect(style?.height, AppTextStyles.solidLineHeight);
    expect(style?.letterSpacing, 0);
    expect(
      tester.widget<Padding>(find.byType(Padding).first).padding,
      const EdgeInsets.only(bottom: AppSpacing.sm),
    );
  });
}
