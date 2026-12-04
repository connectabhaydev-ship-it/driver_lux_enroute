import 'package:driver_lux_enroute/core/services/navigation_service/router.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  // Parent and child need different `extra` types (Choose vehicle →
  // confirmation): the parent's guard must not reject the child's extra.
  GoRouter router() => GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/home', builder: (_, _) => const Text('home')),
      GoRoute(
        path: '/parent',
        redirect: requireExtra<int>('/home'),
        builder: (_, _) => const Text('parent'),
        routes: [
          GoRoute(
            path: 'child',
            redirect: requireExtra<String>('/home'),
            builder: (_, _) => const Text('child'),
          ),
        ],
      ),
    ],
  );

  Future<GoRouter> pump(WidgetTester tester) async {
    final r = router();
    addTearDown(r.dispose);
    await tester.pumpWidget(
      WidgetsApp.router(routerConfig: r, color: const Color(0xFF000000)),
    );
    return r;
  }

  testWidgets('a child route opens with its own extra', (tester) async {
    final r = await pump(tester);
    r.go('/parent/child', extra: 'args');
    await tester.pumpAndSettle();
    expect(find.text('child'), findsOneWidget);
  });

  testWidgets('a route without its extra goes to the fallback', (tester) async {
    final r = await pump(tester);
    r.go('/parent');
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);

    r.go('/parent/child', extra: 1);
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });
}
