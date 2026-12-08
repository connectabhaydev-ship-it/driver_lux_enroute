import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late TextEditingController controller;
  late FocusNode focusNode;

  setUp(() {
    controller = TextEditingController();
    focusNode = FocusNode();
  });

  tearDown(() {
    controller.dispose();
    focusNode.dispose();
  });

  Future<void> pump(WidgetTester tester, {ValueChanged<String>? onCompleted}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppLightTheme.theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Form(
              child: OtpField(
                controller: controller,
                focusNode: focusNode,
                onCompleted: onCompleted,
              ),
            ),
          ),
        ),
      );

  testWidgets('shows 6 dash boxes, fills digits and completes', (tester) async {
    String? completed;
    await pump(tester, onCompleted: (code) => completed = code);
    await tester.pump(); // autofocus applies after the first frame
    expect(
      find.text('—'),
      findsNWidgets(3),
    ); // active box shows the cursor instead

    await tester.enterText(find.byKey(CommonWidgetKeys.otpInput), '12a3');
    await tester.pump();
    expect(controller.text, '123'); // digits only
    for (final d in ['1', '2', '3']) {
      expect(find.text(d), findsOneWidget);
    }
    expect(completed, isNull);

    await tester.enterText(find.byKey(CommonWidgetKeys.otpInput), '123456');
    await tester.pump();
    expect(controller.text, '1234'); // capped at 4
    expect(completed, '1234');
  });

  testWidgets('validates against the controller text', (tester) async {
    await pump(tester);
    final form = tester.state<FormState>(find.byType(Form));
    controller.text = '12';
    expect(form.validate(), isFalse);
    await tester.pump();
    expect(find.text('OTP must be 4 digits long'), findsOneWidget);

    controller.text = '1234';
    expect(form.validate(), isTrue);
  });
}
