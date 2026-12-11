import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/services/navigation_service/common_routes.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_message.dart';
import 'package:driver_lux_enroute/features/chat/presentation/widgets/chat_bubble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tapping a chat photo opens it full screen, back closes it', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: ChatBubble(
              message: ChatMessage(
                messageId: 'm1',
                senderId: 'me',
                receiverId: 'peer',
                isOwn: true,
                type: ChatMessageType.image,
                additionalData: [
                  {'path': '/missing/photo.jpg'},
                ],
              ),
            ),
          ),
        ),
        ...CommonRoutes.routes,
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ChatWidgetKeys.imageMessage('m1')));
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.imageViewerPage), findsOneWidget);

    await tester.tap(find.byKey(CommonWidgetKeys.backButton));
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.imageViewerPage), findsNothing);
  });
}
