import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('spacing scale stays on the 4 dp grid (2 dp only for xxs)', () {
    const scale = [
      AppSpacing.xs,
      AppSpacing.sm,
      AppSpacing.smd,
      AppSpacing.md,
      AppSpacing.mlg,
      AppSpacing.lg,
      AppSpacing.xl,
      AppSpacing.xxl,
      AppSpacing.xxxl,
      AppSpacing.huge,
    ];
    for (final value in scale) {
      expect(value % 4, 0, reason: '$value is off the 4 dp grid');
    }
    expect(scale, orderedEquals([...scale]..sort()));
  });

  test('breakpoints map widths to M3 window size classes', () {
    expect(AppBreakpoints.fromWidth(390), WindowSizeClass.compact);
    expect(AppBreakpoints.fromWidth(600), WindowSizeClass.medium);
    expect(AppBreakpoints.fromWidth(839), WindowSizeClass.medium);
    expect(AppBreakpoints.fromWidth(840), WindowSizeClass.expanded);
    expect(AppBreakpoints.fromWidth(1200), WindowSizeClass.large);
    expect(AppBreakpoints.fromWidth(1600), WindowSizeClass.extraLarge);
    expect(WindowSizeClass.expanded.isAtLeastMedium, isTrue);
    expect(WindowSizeClass.compact.isAtLeastMedium, isFalse);
  });

  test('elevation shadows are empty at level 0 and grow with level', () {
    const color = Color(0xFF000000);
    expect(AppElevation.shadows(AppElevation.level0, color), isEmpty);
    final low = AppElevation.shadows(AppElevation.level1, color);
    final high = AppElevation.shadows(AppElevation.level3, color);
    expect(high.first.blurRadius, greaterThan(low.first.blurRadius));
  });
}
