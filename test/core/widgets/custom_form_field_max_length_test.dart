import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_page.dart';
import 'package:driver_lux_enroute/features/chat/domain/use_cases/chat_use_case.dart';
import 'package:driver_lux_enroute/features/chat/presentation/args/chat_args.dart';
import 'package:driver_lux_enroute/features/chat/presentation/bloc/chat/chat_cubit.dart';
import 'package:driver_lux_enroute/features/chat/presentation/screens/chat_screen.dart';
import 'package:driver_lux_enroute/features/chat/presentation/widgets/chat_composer.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/rate_rider/rate_rider_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/screens/rate_rider_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/auth_test_harness.dart';
import '../../support/fake_chat_repository.dart';
import '../../support/fake_rides_repository.dart';

/// Field limits that differ from the default one (the default limit and the
/// counter of an explicit `maxLength` are in text_fields_test.dart).
void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  void usePhone(WidgetTester tester, double textScale) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  String typed(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).controller.text;

  testWidgets('the counter ends 2 px from the field edge', (tester) async {
    const limit = AppConstants.ratingFeedbackMaxLength;
    await tester.pumpWidget(
      authApp(const Scaffold(body: CustomFormField(maxLength: limit))),
    );
    expect(
      tester.getRect(find.byType(TextField)).right -
          tester.getRect(find.text('0/$limit')).right,
      moreOrLessEquals(AppSpacing.xxs),
    );
  });

  testWidgets('showCounter: false keeps the limit, hides the counter', (
    tester,
  ) async {
    const limit = AppConstants.ratingFeedbackMaxLength;
    await tester.pumpWidget(
      authApp(
        const Scaffold(
          body: CustomFormField(maxLength: limit, showCounter: false),
        ),
      ),
    );
    expect(find.text('0/$limit'), findsNothing);
    await tester.enterText(find.byType(CustomFormField), 'a' * (limit + 1));
    await tester.pump();
    expect(typed(tester), hasLength(limit));
    expect(find.text('$limit/$limit'), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('chat sends 1000 characters, no counter (text ×$scale)', (
      tester,
    ) async {
      const limit = AppConstants.chatMessageMaxLength;
      expect(limit, 1000);
      usePhone(tester, scale);
      final repo = FakeChatRepository(pages: {0: const ChatPage()});
      getIt.registerFactoryParam<ChatCubit, String, void>(
        (peerId, _) =>
            ChatCubit(peerId: peerId, chatUseCase: ChatUseCase(repo)),
      );
      await tester.pumpWidget(
        authApp(
          const ChatScreen(
            args: ChatArgs(peerId: 'peer', name: 'Sam'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0/$limit'), findsNothing);
      if (scale == 1) {
        expect(
          tester.getSize(find.byType(ChatComposer)).height,
          AppSizes.inputHeight,
        );
      }

      await tester.enterText(
        find.byKey(ChatWidgetKeys.messageField),
        'a' * (limit + 1),
      );
      await tester.pump();
      expect(find.text('$limit/$limit'), findsNothing);
      await tester.tap(find.byKey(ChatWidgetKeys.sendButton));
      await tester.pumpAndSettle();
      expect(repo.calls, contains('send:${'a' * limit}'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('rating feedback stops at 500, with a counter (text ×$scale)', (
      tester,
    ) async {
      const limit = AppConstants.ratingFeedbackMaxLength;
      expect(limit, 500);
      usePhone(tester, scale);
      getIt.registerFactoryParam<RateRiderCubit, Ride, void>(
        (ride, _) => RateRiderCubit(
          ride: ride,
          ridesUseCase: RidesUseCase(FakeRidesRepository()),
        ),
      );
      await tester.pumpWidget(
        authApp(const RateRiderScreen(ride: Ride(id: 'b1'))),
      );
      await tester.pumpAndSettle();
      final field = find.byKey(RidesWidgetKeys.rateRemarksField);
      expect(find.text('0/$limit'), findsOneWidget);

      await tester.enterText(field, 'a' * (limit + 1));
      await tester.pumpAndSettle();
      expect(typed(tester), hasLength(limit));

      // Scrolled to the end, the counter is clear of the pinned Submit.
      final counter = find.text('$limit/$limit');
      await tester.ensureVisible(counter);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(counter).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byKey(RidesWidgetKeys.rateSubmitButton)).top,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
