import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/settings/presentation/widgets/settings_header.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpHeader(WidgetTester tester, double textScale) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppLightTheme.theme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const Column(children: [SettingsHeader(title: 'Settings')]),
        ),
      );

  testWidgets('title row has the tab app bar height', (tester) async {
    await pumpHeader(tester, 1);
    expect(
      tester.getTopLeft(find.byKey(SettingsWidgetKeys.avatarImage)).dy,
      AppSizes.tabAppBarHeight,
    );
  });

  testWidgets('title is not cut off at very large text', (tester) async {
    await pumpHeader(tester, 3);
    final title = tester.renderObject<RenderParagraph>(find.text('Settings'));
    expect(title.size.height, title.getMaxIntrinsicHeight(title.size.width));
    expect(tester.takeException(), isNull);
  });
}
