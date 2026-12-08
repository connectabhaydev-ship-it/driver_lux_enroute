import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';
import '../universal_image.dart';

/// One tab of [AppBottomNavBar].
@immutable
class AppNavItem {
  const AppNavItem({required this.icon, required this.label, required this.id});

  /// A provided SVG (tinted by the bar).
  final SvgGenImage icon;
  final String label;

  /// Stable id for the widget key (`common_bottomNav_tab_<id>`).
  final String id;
}

/// Bottom navigation (design: Home / Trip History / Profile). Muted surface
/// with rounded top corners and a hairline border; the active tab is yellow
/// with an indicator bar hanging from the top edge, the others are black.
///
/// Height is [AppSizes.navigationBarHeight] including the system bottom
/// inset, growing only if the inset leaves less than
/// [AppSizes.navigationBarContentHeight] for the tabs.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final side = BorderSide(color: colors.outlineVariant);
    return SizedBox(
      height: math.max(
        AppSizes.navigationBarHeight,
        bottomInset + AppSizes.navigationBarContentHeight,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: AppRadius.navigationBar,
          border: Border(top: side, left: side, right: side),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, item) in items.indexed)
                Expanded(
                  child: Semantics(
                    selected: i == currentIndex,
                    child: PressableContainer(
                      key: CommonWidgetKeys.bottomNavTab(item.id),
                      onTap: () => onTap(i),
                      tooltip: item.label,
                      child: _Tab(item: item, active: i == currentIndex),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.active});

  final AppNavItem item;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = active ? colors.tertiary : colors.onSurface;
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: AppMotion.fast,
            width: AppSizes.navIndicatorWidth,
            height: AppSizes.navIndicatorHeight,
            decoration: BoxDecoration(
              color: active ? colors.tertiary : Colors.transparent,
              borderRadius: const BorderRadius.vertical(
                bottom: AppRadius.radiusXs,
              ),
            ),
          ),
          AppSpacing.vGapSm,
          UniversalImage(
            path: item.icon.path,
            width: AppSizes.iconMd,
            height: AppSizes.iconMd,
            color: color,
          ),
          AppSpacing.vGapXs,
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
