import 'package:flutter_neumorphism_ui/flutter_neumorphism_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';

/// Round icon button (design: dialog close ✕, also the app's back button):
/// a 44 dp circle with a faint top-left → bottom-right gradient, a thin white
/// rim, a raised neumorphic shadow (dark bottom-right, light top-left) and the icon in the middle (preset icons at their
/// own drawn size, custom icons at [AppSizes.iconMd]).
///
/// ```dart
/// AppCircleButton.close(onTap: () => Navigator.pop(context))
/// AppCircleButton.back(onTap: () => context.pop())
/// AppCircleButton(icon: Assets.svgs.more.svg(), onTap: _openMenu, semanticLabel: l10n.kMore)
/// ```
/// `.close()` / `.back()` carry their shared widget keys unless a `key` is passed.
/// [badge] (e.g. an unread count) sits on the top-end corner and taps with
/// the button.
class AppCircleButton extends StatelessWidget {
  const AppCircleButton({
    required this.icon,
    required this.onTap,
    this.semanticLabel,
    this.badge,
    super.key,
  }) : _preset = null;

  /// Red ✕ — closes a dialog or sheet.
  const AppCircleButton.close({
    required this.onTap,
    this.semanticLabel,
    Key? key,
  }) : icon = const _TintedIcon.close(),
       _preset = _Preset.close,
       badge = null,
       super(key: key ?? CommonWidgetKeys.closeButton);

  /// ← — navigates back.
  const AppCircleButton.back({
    required this.onTap,
    this.semanticLabel,
    Key? key,
  }) : icon = const _TintedIcon.back(),
       _preset = _Preset.back,
       badge = null,
       super(key: key ?? CommonWidgetKeys.backButton);

  /// A provided asset widget, sized to [AppSizes.iconMd].
  final Widget icon;
  final VoidCallback? onTap;

  /// Screen-reader label and tooltip. Defaults to the platform's localized
  /// "Close" / "Back" for the presets; pass one for a custom [icon].
  final String? semanticLabel;

  /// Overlaid on the top-end corner; null shows none.
  final Widget? badge;
  final _Preset? _preset;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label =
        semanticLabel ??
        switch (_preset) {
          _Preset.close => MaterialLocalizations.of(context).closeButtonTooltip,
          _Preset.back => MaterialLocalizations.of(context).backButtonTooltip,
          null => null,
        };
    return PressableContainer(
      onTap: onTap,
      semanticLabel: label,
      tooltip: label,
      child: _withBadge(
        // Taps stay on PressableContainer; the package only paints the shadows.
        FlutterNeumorphism(
          width: AppSizes.circleButton,
          height: AppSizes.circleButton,
          padding: EdgeInsets.zero,
          style: NeumorphismStyle(
            color: colors.surface,
            shape: BoxShape.circle,
            depth: AppElevation.level4,
            darkShadow: colors.shadow.withValues(alpha: AppOpacity.dragged),
            lightShadow: colors.surface,
          ),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(
                    colors.onSurface.withValues(alpha: AppOpacity.faintTint),
                    colors.surface,
                  ),
                  colors.surface,
                ],
              ),
              border: Border.all(
                color: colors.surface,
                width: AppSizes.borderThin,
              ),
            ),
            child: _preset == null
                ? SizedBox.square(dimension: AppSizes.iconMd, child: icon)
                : icon,
          ),
        ),
      ),
    );
  }

  Widget _withBadge(Widget button) => switch (badge) {
    final badge? => Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        PositionedDirectional(top: 0, end: 0, child: badge),
      ],
    ),
    null => button,
  };
}

enum _Preset { close, back }

/// Built-in icons of the presets, tinted from the theme at build time.
class _TintedIcon extends StatelessWidget {
  const _TintedIcon.close() : _isClose = true;
  const _TintedIcon.back() : _isClose = false;

  final bool _isClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = _isClose ? colors.error : colors.onSurface;
    final filter = ColorFilter.mode(color, BlendMode.srcIn);
    return _isClose
        ? Assets.svgs.cross.svg(colorFilter: filter)
        : Assets.svgs.arrowBack.svg(colorFilter: filter);
  }
}
