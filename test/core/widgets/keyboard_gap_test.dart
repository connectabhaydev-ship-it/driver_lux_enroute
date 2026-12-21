import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/sign_up_param.dart';
import 'package:driver_lux_enroute/features/auth/presentation/args/reset_password_args.dart';
import 'package:driver_lux_enroute/features/auth/presentation/args/vehicle_details_args.dart';
import 'package:driver_lux_enroute/features/auth/presentation/args/verify_otp_args.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/login_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/vehicle_details_screen.dart';
import 'package:driver_lux_enroute/features/auth/presentation/screens/verify_otp_screen.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_page.dart';
import 'package:driver_lux_enroute/features/chat/domain/use_cases/chat_use_case.dart';
import 'package:driver_lux_enroute/features/chat/presentation/args/chat_args.dart';
import 'package:driver_lux_enroute/features/chat/presentation/bloc/chat/chat_cubit.dart';
import 'package:driver_lux_enroute/features/chat/presentation/screens/chat_screen.dart';
import 'package:driver_lux_enroute/features/chat/presentation/widgets/chat_composer.dart';
import 'package:driver_lux_enroute/features/settings/presentation/screens/change_password_screen.dart';
import 'package:driver_lux_enroute/features/settings/presentation/widgets/change_contact_dialog.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/auth_test_harness.dart';
import '../../support/fake_chat_repository.dart';

/// A focused field keeps at least 50 px above the keyboard.
void main() {
  const screen = Size(390, 844);
  const keyboard = 336.0;
  const minGap = 50.0;

  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  void usePhone(WidgetTester tester) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = screen;
    addTearDown(tester.view.reset);
  }

  Future<void> openKeyboard(WidgetTester tester) async {
    for (final inset in [keyboard / 2, keyboard]) {
      tester.view.viewInsets = FakeViewPadding(bottom: inset);
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  /// Focuses [field], opens the keyboard and checks the field is clear of it
  /// and still focused.
  Future<void> expectClear(WidgetTester tester, Finder field) async {
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.tap(field);
    await openKeyboard(tester);
    final rect = tester.getRect(field);
    expect(
      screen.height - keyboard - rect.bottom,
      greaterThanOrEqualTo(minGap),
    );
    expect(rect.top, greaterThanOrEqualTo(0));
    final input = tester.widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    expect(input.focusNode.hasFocus, isTrue);
  }

  Future<void> pumpLast(WidgetTester tester, Widget field, {Widget? action}) =>
      tester.pumpWidget(
        authApp(
          AppScaffold(
            scrollable: true,
            bottomAction: action,
            body: Column(children: [const SizedBox(height: 900), field]),
          ),
        ),
      );

  testWidgets('last field of a form', (tester) async {
    usePhone(tester);
    await pumpLast(tester, const CustomFormField());
    await expectClear(tester, find.byType(CustomFormField));
  });

  testWidgets('multi-line field above a pinned button', (tester) async {
    usePhone(tester);
    await pumpLast(
      tester,
      const CustomFormField(maxLines: 5),
      action: AppButton.primary(label: 'Save', onPressed: () {}),
    );
    await expectClear(tester, find.byType(CustomFormField));
  });

  testWidgets('multi-line last field', (tester) async {
    usePhone(tester);
    await pumpLast(tester, const CustomFormField(maxLines: 5));
    await expectClear(tester, find.byType(CustomFormField));
  });

  testWidgets('OTP boxes', (tester) async {
    usePhone(tester);
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    await pumpLast(
      tester,
      OtpField(controller: controller, focusNode: focusNode, autofocus: false),
    );
    await expectClear(tester, find.byType(OtpField));
  });

  testWidgets('the extra scroll room goes away with the keyboard', (
    tester,
  ) async {
    usePhone(tester);
    await pumpLast(tester, const CustomFormField());
    EdgeInsetsGeometry? padding() => tester
        .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
        .padding;
    expect(padding(), EdgeInsets.zero);
    await openKeyboard(tester);
    expect(padding(), const EdgeInsets.only(bottom: AppSpacing.keyboardGap));
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(padding(), EdgeInsets.zero);
  });

  final screens = <String, (Widget, List<Key>)>{
    'Login': (
      const LoginScreen(),
      [AuthWidgetKeys.loginEmailField, AuthWidgetKeys.loginPasswordField],
    ),
    'Sign up': (
      const SignUpScreen(),
      [AuthWidgetKeys.signUpFullNameField, AuthWidgetKeys.signUpPasswordField],
    ),
    'Forgot password': (
      const ForgotPasswordScreen(),
      [AuthWidgetKeys.forgotPasswordPhoneField],
    ),
    'Reset password': (
      const ResetPasswordScreen(
        args: ResetPasswordArgs(mobile: '+15551234567', resetToken: 't'),
      ),
      [
        AuthWidgetKeys.resetPasswordField,
        AuthWidgetKeys.resetPasswordConfirmField,
      ],
    ),
    'Vehicle details': (
      const VehicleDetailsScreen(
        args: VehicleDetailsArgs(
          account: SignUpParams(
            fullName: 'Alex',
            email: 'a@b.co',
            phone: '+15551234567',
            password: 'Secret#1',
            otpToken: '1',
          ),
        ),
      ),
      [
        AuthWidgetKeys.vehicleDetailsRegistrationNumberField,
        AuthWidgetKeys.vehicleDetailsPlateNumberField,
      ],
    ),
    'Change password': (
      const ChangePasswordScreen(),
      [
        SettingsWidgetKeys.changePasswordCurrentField,
        SettingsWidgetKeys.changePasswordConfirmField,
      ],
    ),
  };
  for (final MapEntry(key: name, value: (page, fields)) in screens.entries) {
    testWidgets('$name fields', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(authApp(page));
      await tester.pumpAndSettle();
      for (final key in fields) {
        tester.view.viewInsets = FakeViewPadding.zero;
        await tester.pumpAndSettle();
        await expectClear(tester, find.byKey(key));
      }
    });
  }

  testWidgets('Verify code boxes', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(
      authApp(
        const VerifyOtpScreen(
          args: VerifyOtpArgs(
            recipient: '+15551234567',
            purpose: OtpPurpose.signUp,
            channel: OtpChannel.phone,
          ),
        ),
      ),
    );
    await tester.pump();
    await expectClear(tester, find.byType(OtpField));
  });

  testWidgets('change email dialog', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(
      authApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                ChangeContactDialog.show(context, channel: OtpChannel.email),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await expectClear(
      tester,
      find.byKey(SettingsWidgetKeys.changeContactEmailField),
    );
  });

  testWidgets('the chat composer stays pinned on the keyboard', (tester) async {
    usePhone(tester);
    getIt.registerFactoryParam<ChatCubit, String, void>(
      (peerId, _) => ChatCubit(
        peerId: peerId,
        chatUseCase: ChatUseCase(
          FakeChatRepository(pages: {0: const ChatPage()}),
        ),
      ),
    );
    await tester.pumpWidget(
      authApp(
        const ChatScreen(
          args: ChatArgs(peerId: 'peer', name: 'Sam'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChatWidgetKeys.messageField));
    await openKeyboard(tester);
    expect(
      tester.getRect(find.byType(ChatComposer)).bottom,
      screen.height - keyboard - AppSpacing.sm,
    );
  });

  testWidgets('the form comes down evenly as the keyboard closes', (
    tester,
  ) async {
    usePhone(tester);
    const homeIndicator = 34.0;
    const step = 12.0;
    void keyboardAt(double height) {
      tester.view
        ..viewInsets = FakeViewPadding(bottom: height)
        ..viewPadding = const FakeViewPadding(bottom: homeIndicator)
        ..padding = FakeViewPadding(
          bottom: (homeIndicator - height).clamp(0, homeIndicator).toDouble(),
        );
    }

    keyboardAt(0);
    await pumpLast(tester, const CustomFormField());
    final field = find.byType(CustomFormField);
    await tester.ensureVisible(field);
    await tester.tap(field);
    keyboardAt(keyboard);
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();

    var top = tester.getRect(field).top;
    for (var height = keyboard - step; height >= 0; height -= step) {
      keyboardAt(height);
      await tester.pump();
      final next = tester.getRect(field).top;
      // No stall and no snap: close to the keyboard's own step every frame.
      expect(next - top, inInclusiveRange(step - 1, step * 1.25));
      top = next;
    }
    await tester.pumpAndSettle();
    expect(tester.getRect(field).top, moreOrLessEquals(top));
  });
}
