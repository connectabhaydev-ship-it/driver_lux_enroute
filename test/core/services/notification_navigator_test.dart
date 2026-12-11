import 'package:driver_lux_enroute/core/constants/route_paths.dart';
import 'package:driver_lux_enroute/core/services/navigation_service/router.dart';
import 'package:driver_lux_enroute/core/services/notification_service/model/push_notification_model.dart';
import 'package:driver_lux_enroute/core/services/notification_service/navigator/notification_navigator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<GoRouter> pumpNotFound(
    WidgetTester tester, {
    required bool signedIn,
    required Map<String, dynamic> push,
  }) async {
    final router = GoRouter(
      initialLocation: '/splash',
      redirect: (_, state) => sessionRedirect(state, signedIn: signedIn),
      errorBuilder: (_, _) => const Text('not found'),
      routes: [
        for (final path in ['/splash', '/login', RoutePaths.history])
          GoRoute(path: path, builder: (_, _) => Text(path)),
        GoRoute(
          path: Uri.parse(RoutePaths.chatLink('u1')).path,
          builder: (_, _) => const Text('chat'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    final navigator = NotificationNavigator(router, () => signedIn);
    router.go('/missing');
    await tester.pumpAndSettle();
    expect(find.text('not found'), findsOneWidget);

    navigator.open(PushNotificationModel.fromData(push));
    await tester.pumpAndSettle();
    return router;
  }

  const chatPush = {'type': 'newMessage', 'senderId': 'u1'};

  testWidgets('a chat push tapped on Page not found opens over home', (
    tester,
  ) async {
    final router = await pumpNotFound(tester, signedIn: true, push: chatPush);
    expect(find.text('chat'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text(RoutePaths.history), findsOneWidget);
  });

  testWidgets('a ride push tapped on Page not found opens the rides', (
    tester,
  ) async {
    await pumpNotFound(
      tester,
      signedIn: true,
      push: const {'type': 'driverAssigned'},
    );
    expect(find.text(RoutePaths.history), findsOneWidget);
  });

  testWidgets('signed out, a push tapped on Page not found is dropped', (
    tester,
  ) async {
    await pumpNotFound(tester, signedIn: false, push: chatPush);
    expect(find.text('not found'), findsOneWidget);
  });
}
