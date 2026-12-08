import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../buttons/app_circle_button.dart';
import '../universal_image.dart';

/// One row of an [AppMoreMenu].
@immutable
class AppMenuItem {
  const AppMenuItem({required this.label, required this.onTap, this.key});

  final String label;
  final VoidCallback? onTap;

  /// Widget key of the row (Appium).
  final Key? key;
}

/// ⋮ circle button that opens a small menu below it (design: trip details
/// "View Receipt" / "Get help with this ride"). The hovered / focused row is
/// a black pill with white text; the others are gray.
class AppMoreMenu extends StatelessWidget {
  const AppMoreMenu({required this.items, this.buttonKey, super.key});

  final List<AppMenuItem> items;

  /// Widget key of the ⋮ button (Appium).
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final itemStyle = ButtonStyle(
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),
      padding: const WidgetStatePropertyAll(AppSpacing.hMd),
      textStyle: WidgetStatePropertyAll(context.text.bodyLarge),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => _highlighted(states) ? colors.onSurface : null,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            _highlighted(states) ? colors.surface : colors.onSurfaceVariant,
      ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    );
    return MenuAnchor(
      alignmentOffset: const Offset(0, AppSpacing.xs),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.surface),
        elevation: const WidgetStatePropertyAll(AppElevation.menu),
        padding: const WidgetStatePropertyAll(AppSpacing.allXs),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: AppRadius.rLg),
        ),
      ),
      menuChildren: [
        for (final item in items)
          MenuItemButton(
            key: item.key,
            style: itemStyle,
            onPressed: item.onTap,
            child: Text(item.label),
          ),
      ],
      builder: (context, controller, _) => AppCircleButton(
        key: buttonKey ?? CommonWidgetKeys.moreButton,
        icon: UniversalImage(path: Assets.svgs.more.path),
        semanticLabel: context.l10n.kMoreOptions,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }

  static bool _highlighted(Set<WidgetState> states) =>
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.focused) ||
      states.contains(WidgetState.pressed);
}
