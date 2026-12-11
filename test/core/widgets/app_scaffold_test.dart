import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('bottom action is pinned below the body', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: const AppScaffold(
          scrollable: true,
          body: Text('Body'),
          bottomAction: Text('Action'),
        ),
      ),
    );
    final screen = tester.getSize(find.byType(Scaffold));
    expect(
      tester.getTopLeft(find.text('Body')).dx,
      AppSpacing.screenHorizontal,
    );
    expect(
      tester.getBottomLeft(find.text('Action')).dy,
      greaterThan(screen.height * 0.9),
    );
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  group('bottom inset', () {
    const inset = 80.0;

    Future<void> pump(
      WidgetTester tester, {
      required Widget body,
      bool safeBottom = true,
      bool scrollable = true,
      bool centered = false,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.only(bottom: inset)),
          child: AppScaffold(
            padded: false,
            scrollable: scrollable,
            centered: centered,
            safeBottom: safeBottom,
            body: body,
          ),
        ),
      ),
    );

    double screenBottom(WidgetTester tester) =>
        tester.getBottomLeft(find.byType(Scaffold)).dy;

    testWidgets('safeBottom keeps the body above it', (tester) async {
      await pump(tester, scrollable: false, body: const SizedBox.expand());
      expect(
        tester.getBottomLeft(find.byType(SizedBox).last).dy,
        screenBottom(tester) - inset,
      );
    });

    testWidgets('safeBottom off: a fixed body runs behind it', (tester) async {
      await pump(
        tester,
        scrollable: false,
        safeBottom: false,
        body: const SizedBox.expand(),
      );
      expect(
        tester.getBottomLeft(find.byType(SizedBox).last).dy,
        screenBottom(tester),
      );
    });

    testWidgets('safeBottom off: a scrollable body runs behind it and ends '
        'clear of it', (tester) async {
      await pump(
        tester,
        safeBottom: false,
        body: const Column(children: [SizedBox(height: 2000), Text('Last')]),
      );
      final view = find.byType(SingleChildScrollView);
      expect(tester.getBottomLeft(view).dy, screenBottom(tester));
      await tester.drag(view, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.text('Last')).dy,
        moreOrLessEquals(screenBottom(tester) - inset),
      );
    });

    testWidgets('safeBottom off: a short centred body is centred above it and '
        "doesn't scroll", (tester) async {
      await pump(
        tester,
        safeBottom: false,
        centered: true,
        body: const Text('Body'),
      );
      expect(
        tester.getCenter(find.text('Body')).dy,
        moreOrLessEquals((screenBottom(tester) - inset) / 2, epsilon: 1),
      );
      final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(scroll.position.maxScrollExtent, 0);
    });
  });
}
