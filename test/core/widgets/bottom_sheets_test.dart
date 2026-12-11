import 'dart:async';

import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Sheet handles stay in place while the content scrolls.
void main() {
  Widget app(Widget home) => MaterialApp(
    theme: AppLightTheme.theme,
    home: Scaffold(body: home),
  );

  testWidgets('draggable sheet: handle is pinned and drags the sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Stack(
          children: [
            AppDraggableSheet(
              child: Column(
                children: [
                  for (var i = 0; i < 40; i++)
                    SizedBox(height: 50, child: Text('row $i')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final handle = find.byType(AppSheetHandle);
    final resting = tester.getTopLeft(handle).dy;

    // Drag the handle (its centre is the gap above the pill): opens fully.
    await tester.drag(handle, const Offset(0, -400), warnIfMissed: false);
    await tester.pumpAndSettle();
    final open = tester.getTopLeft(handle).dy;
    expect(open, lessThan(resting));

    // Scroll the content: the handle stays, the first row goes under it.
    await tester.drag(find.text('row 5'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(handle).dy, open);
    expect(tester.getTopLeft(find.text('row 0')).dy, lessThan(open));
  });

  testWidgets('draggable sheet: reported extent matches its real top', (
    tester,
  ) async {
    double? extent;
    await tester.pumpWidget(
      app(
        Stack(
          children: [
            AppDraggableSheet(
              onExtentChanged: (value) => extent = value,
              child: const SizedBox(height: 300),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Content shorter than the resting size: the sheet stops at handle +
    // content, and buttons floated on the extent sit right on its edge.
    final space = tester.getSize(find.byType(AppDraggableSheet)).height;
    final top = tester.getTopLeft(find.byType(AppSheetHandle)).dy;
    expect(space - top, moreOrLessEquals(AppSheetHandle.height + 300));
    expect(extent! * space, moreOrLessEquals(space - top));
  });

  testWidgets('option sheet: title stays while a long list scrolls', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => unawaited(
              AppOptionSheet.show<int>(
                context,
                title: 'title',
                options: [
                  for (var i = 0; i < 30; i++)
                    AppOption(value: i, label: 'option $i'),
                ],
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final title = tester.getTopLeft(find.text('title')).dy;
    final first = tester.getTopLeft(find.text('option 0')).dy;

    await tester.drag(find.text('option 1'), const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('title')).dy, title);
    expect(tester.getTopLeft(find.text('option 0')).dy, lessThan(first));
  });
}
