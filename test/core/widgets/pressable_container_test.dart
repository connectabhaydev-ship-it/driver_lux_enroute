import 'package:driver_lux_enroute/core/design_system/tokens/app_motion.dart';
import 'package:driver_lux_enroute/core/widgets/pressable_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('calls onTap and onLongPress', (tester) async {
    var taps = 0;
    var longPresses = 0;
    await tester.pumpWidget(
      _wrap(
        PressableContainer(
          onTap: () => taps++,
          onLongPress: () => longPresses++,
          child: const SizedBox.square(dimension: 100, child: Text('Card')),
        ),
      ),
    );

    await tester.tap(find.text('Card'));
    await tester.pumpAndSettle();
    expect(taps, 1);

    await tester.longPress(find.text('Card'));
    await tester.pumpAndSettle();
    expect(longPresses, 1);
  });

  testWidgets('shrinks while pressed and springs back', (tester) async {
    await tester.pumpWidget(
      _wrap(
        PressableContainer(
          onTap: () {},
          child: const SizedBox.square(dimension: 100, child: Text('Card')),
        ),
      ),
    );
    ScaleTransition scale() => tester.widget<ScaleTransition>(
      find.descendant(
        of: find.byType(PressableContainer),
        matching: find.byType(ScaleTransition),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Card')),
    );
    await tester.pumpAndSettle();
    expect(scale().scale.value, closeTo(0.95, 0.001));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(scale().scale.value, 1);
  });

  testWidgets('is a button for screen readers and inert when disabled', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        const PressableContainer(
          onTap: null,
          semanticLabel: 'Open booking',
          child: SizedBox.square(dimension: 100),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(PressableContainer)),
      matchesSemantics(
        label: 'Open booking',
        isButton: true,
        hasEnabledState: true,
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressableContainer)),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ScaleTransition>(
            find.descendant(
              of: find.byType(PressableContainer),
              matching: find.byType(ScaleTransition),
            ),
          )
          .scale
          .value,
      1,
    );
    await gesture.up();
    semantics.dispose();
  });

  testWidgets('a tap that opens a screen leaves no press to replay on return', (
    tester,
  ) async {
    final nav = GlobalKey<NavigatorState>();
    const key = ValueKey('pressable');
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        home: Scaffold(
          body: Center(
            child: PressableContainer(
              key: key,
              onTap: () => nav.currentState!.push(
                MaterialPageRoute<void>(builder: (_) => const Scaffold()),
              ),
              child: const SizedBox.square(dimension: 50),
            ),
          ),
        ),
      ),
    );
    double scale() => tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byKey(key, skipOffstage: false),
            matching: find.byType(ScaleTransition, skipOffstage: false),
          ),
        )
        .scale
        .value;

    await tester.tap(find.byKey(key));
    await tester.pump();
    await tester.pump(AppMotion.instant ~/ 2);
    expect(scale(), 1, reason: 'press dropped once the route is covered');

    await tester.pumpAndSettle();
    nav.currentState!.pop();
    await tester.pump();
    expect(scale(), 1);
    await tester.pumpAndSettle();
    expect(scale(), 1);
  });

  testWidgets('a router-driven page push also drops the press', (tester) async {
    // Routers (go_router) rebuild the Navigator's pages during build.
    final pages = ValueNotifier<List<Page<void>>>([]);
    addTearDown(pages.dispose);
    const key = ValueKey('pressable');
    const second = MaterialPage<void>(
      key: ValueKey('second'),
      child: Scaffold(),
    );
    pages.value = [
      MaterialPage<void>(
        key: const ValueKey('first'),
        child: Scaffold(
          body: Center(
            child: PressableContainer(
              key: key,
              onTap: () => pages.value = [...pages.value, second],
              child: const SizedBox.square(dimension: 50),
            ),
          ),
        ),
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder<List<Page<void>>>(
          valueListenable: pages,
          builder: (_, value, _) => Navigator(
            pages: value,
            onDidRemovePage: (page) =>
                pages.value = [...pages.value]..remove(page),
          ),
        ),
      ),
    );
    double scale() => tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byKey(key, skipOffstage: false),
            matching: find.byType(ScaleTransition, skipOffstage: false),
          ),
        )
        .scale
        .value;

    await tester.tap(find.byKey(key));
    await tester.pump();
    await tester.pump(AppMotion.instant ~/ 2);
    expect(scale(), 1, reason: 'press dropped once the route is covered');

    await tester.pumpAndSettle();
    pages.value = pages.value.sublist(0, 1);
    await tester.pump();
    expect(scale(), 1);
    await tester.pumpAndSettle();
    expect(scale(), 1);
  });

  testWidgets('a tab covered by a root route keeps no press', (tester) async {
    final root = GlobalKey<NavigatorState>();
    const key = ValueKey('pressable');
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: root,
        // A nested navigator, like a shell tab.
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              body: Center(
                child: PressableContainer(
                  key: key,
                  onTap: () => root.currentState!.push(
                    MaterialPageRoute<void>(builder: (_) => const Scaffold()),
                  ),
                  child: const SizedBox.square(dimension: 50),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final state = tester.state(find.byKey(key));
    double scale() => tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byKey(key, skipOffstage: false),
            matching: find.byType(ScaleTransition, skipOffstage: false),
          ),
        )
        .scale
        .value;

    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    expect(tester.state(find.byKey(key, skipOffstage: false)), same(state));
    root.currentState!.pop();
    await tester.pump();
    expect(scale(), 1);
    await tester.pumpAndSettle();
    expect(scale(), 1);
  });

  testWidgets('tooltip shows on long-press and labels the button', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PressableContainer(
          onTap: () {},
          tooltip: 'Back',
          child: const SizedBox.square(dimension: 48),
        ),
      ),
    );

    expect(find.byType(Tooltip), findsOneWidget);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    await tester.longPress(find.byType(PressableContainer));
    await tester.pumpAndSettle();
    expect(find.text('Back'), findsOneWidget);
  });
}
