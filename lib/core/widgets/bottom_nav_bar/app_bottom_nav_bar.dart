import 'dart:ui';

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

  /// A provided SVG (tinted by the bar; its own opacities are kept).
  final SvgGenImage icon;

  /// Tooltip and screen-reader label (the bar shows icons only).
  final String label;

  /// Stable id for the widget key (`common_bottomNav_tab_<id>`).
  final String id;
}

/// Floating bottom navigation (driver design): a black, fully rounded bar
/// inset from the screen edges and lifted above the system inset. An optional
/// [leading] logo sits first (not a tab; tappable with [onLeadingTap]); then the icon-only tabs, the active
/// one white and the others dimmed. The strip around the bar is frosted
/// (blurred, translucent surface) so content scrolling underneath shows
/// through; the host scaffold sets `extendBody`.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.leading,
    this.onLeadingTap,
    this.leadingLabel,
    super.key,
  }) : assert(
         onLeadingTap == null || leadingLabel != null,
         'A tappable logo needs a label',
       );

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Brand mark before the tabs (e.g. the LUX logo).
  final Widget? leading;

  /// Tap on [leading]; null = a plain logo.
  final VoidCallback? onLeadingTap;

  /// Tooltip and screen-reader label of a tappable [leading].
  final String? leadingLabel;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppSizes.backdropBlur,
          sigmaY: AppSizes.backdropBlur,
        ),
        child: ColoredBox(
          color: context.colors.surface.withValues(
            alpha: AppOpacity.frostedSurface,
          ),
          child: _bar(context, leading),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, Widget? leading) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: AppSpacing.hMd,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.primary,
            borderRadius: AppRadius.navigationBar,
          ),
          // Intrinsic height so every tab stretches to the full bar height:
          // the whole slot (not just the icon) is the touch target.
          child: Padding(
            padding: AppSpacing.navigationBar,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Same equal-width slot as each tab, so the gaps stay even.
                  if (leading != null) Expanded(child: _leadingSlot(leading)),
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
        ),
      ),
    );
  }

  Widget _leadingSlot(Widget leading) {
    final slot = Padding(
      padding: AppSpacing.navigationSlot,
      child: Center(child: leading),
    );
    if (onLeadingTap == null) return slot;
    return PressableContainer(
      key: CommonWidgetKeys.bottomNavLogoButton,
      onTap: onLeadingTap,
      tooltip: leadingLabel,
      child: slot,
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.active});

  final AppNavItem item;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final onBar = context.colors.onPrimary;
    // Same square box for every icon, centred in an equal-width slot.
    return Padding(
      padding: AppSpacing.navigationSlot,
      child: Center(
        child: UniversalImage(
          path: item.icon.path,
          width: AppSizes.navIcon,
          height: AppSizes.navIcon,
          color: active
              ? onBar
              : onBar.withValues(alpha: AppOpacity.inactiveNavIcon),
        ),
      ),
    );
  }
}
