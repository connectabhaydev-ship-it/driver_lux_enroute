import 'package:driver_lux_enroute/core/design_system/tokens/app_motion.dart';
import 'package:driver_lux_enroute/core/extensions/extensions.dart';
import 'package:driver_lux_enroute/core/motion/motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: child),
  ),
);

Widget _switcher({required bool loading}) => SkeletonSwitcher(
  loading: loading,
  skeleton: const Text('Skeleton'),
  child: const EntranceAnimation(child: Text('Content')),
);

/// The same inside a scroll view.
Widget _slivers({required bool loading, VoidCallback? onTap}) =>
    CustomScrollView(
      slivers: [
        SkeletonSwitcher.sliver(
          loading: loading,
          skeleton: SliverList.list(
            children: const [SizedBox(height: 300, child: Text('Skeleton'))],
          ),
          child: SliverList.list(
            children: [
              EntranceAnimation(
                child: GestureDetector(
                  onTap: onTap,
                  child: const SizedBox(height: 100, child: Text('Content')),
                ),
              ),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: Text('After')),
      ],
    );

/// Opacity of [text] on screen: every fade above it, multiplied.
double _opacity(WidgetTester tester, String text) => tester
    .widgetList<FadeTransition>(
      find.ancestor(
        of: find.text(text),
        matching: find.descendant(
          of: find.byType(SkeletonSwitcher),
          matching: find.byType(FadeTransition),
        ),
      ),
    )
    .fold(1, (value, fade) => value * fade.opacity.value);

/// Opacity of the sliver side holding [text].
double _sliverOpacity(WidgetTester tester, String text) => tester
    .widget<SliverFadeTransition>(
      find.ancestor(
        of: find.text(text),
        matching: find.byType(SliverFadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  testWidgets('content is opaque under the fading skeleton', (tester) async {
    await tester.pumpWidget(_app(_switcher(loading: true)));
    await tester.pumpWidget(_app(_switcher(loading: false)));
    await tester.pump(AppMotion.normal ~/ 2);

    expect(_opacity(tester, 'Content'), 1);
    expect(_opacity(tester, 'Skeleton'), inExclusiveRange(0, 1));
    final stack = tester.widget<Stack>(
      find.descendant(
        of: find.byType(SkeletonSwitcher),
        matching: find.byType(Stack),
      ),
    );
    expect(stack.children, hasLength(2));

    await tester.pumpAndSettle();
    expect(find.text('Skeleton'), findsNothing);
  });

  testWidgets('content without a skeleton keeps its entrance', (tester) async {
    await tester.pumpWidget(_app(_switcher(loading: false)));
    expect(_opacity(tester, 'Content'), 0);
    await tester.pumpAndSettle();
    expect(_opacity(tester, 'Content'), 1);
  });

  testWidgets('switches instantly with reduce motion', (tester) async {
    await tester.pumpWidget(_app(_switcher(loading: true), reduceMotion: true));
    await tester.pumpWidget(
      _app(_switcher(loading: false), reduceMotion: true),
    );
    await tester.pump();
    expect(find.text('Skeleton'), findsNothing);
  });

  testWidgets('skeletonize removes the shimmer once loaded', (tester) async {
    await tester.pumpWidget(_app(const Text('A').skeletonize()));
    expect(find.bySubtype<Skeletonizer>(), findsOneWidget);
    await tester.pumpWidget(_app(const Text('A').skeletonize(loading: false)));
    await tester.pumpAndSettle();
    expect(find.bySubtype<Skeletonizer>(), findsNothing);
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('a skeleton cut short fades out too', (tester) async {
    await tester.pumpWidget(_app(_switcher(loading: false)));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(_switcher(loading: true)));
    await tester.pump(AppMotion.normal ~/ 2);
    await tester.pumpWidget(_app(_switcher(loading: false)));
    await tester.pump(AppMotion.normal ~/ 10);
    expect(_opacity(tester, 'Skeleton'), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(find.text('Skeleton'), findsNothing);
  });

  testWidgets('sliver: opaque content sets the size and takes the taps', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(_app(_slivers(loading: true)));
    expect(tester.getTopLeft(find.text('After')).dy, 300);

    await tester.pumpWidget(
      _app(_slivers(loading: false, onTap: () => taps++)),
    );
    await tester.pump(AppMotion.normal ~/ 2);
    expect(_sliverOpacity(tester, 'Content'), 1);
    expect(_opacity(tester, 'Content'), 1);
    expect(_sliverOpacity(tester, 'Skeleton'), inExclusiveRange(0, 1));
    expect(tester.getTopLeft(find.text('After')).dy, 100);
    await tester.tap(find.text('Content'));
    expect(taps, 1);

    await tester.pumpAndSettle();
    expect(find.text('Skeleton'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sliver: switches instantly with reduce motion', (tester) async {
    await tester.pumpWidget(_app(_slivers(loading: true), reduceMotion: true));
    await tester.pumpWidget(_app(_slivers(loading: false), reduceMotion: true));
    await tester.pump();
    expect(find.text('Skeleton'), findsNothing);
  });
}
