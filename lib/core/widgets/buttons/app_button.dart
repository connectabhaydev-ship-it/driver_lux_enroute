import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../motion/motion.dart';
import '../app_loading_indicator.dart';
import '../pressable_container.dart';

/// Visual style of [AppButton] (design: buttons).
enum AppButtonVariant {
  /// Black pill, white label: main action ("Login", "Share Ride").
  primary,

  /// Red pill, white label: destructive action ("Cancel Ride").
  destructive,

  /// Light-gray pill with a thin border and dark label: alternative
  /// actions, social sign-in ("Continue with Google").
  secondary,

  /// Green pill, white label: positive action ("Accept" a ride request).
  success,
}

/// The app's button. Pill-shaped, 72 dp tall by default, full width by default, with
/// press feedback from [PressableContainer].
///
/// ```dart
/// AppButton.primary(label: l10n.kLogin, onPressed: _login, isLoading: state.apiStatus.isLoading);
/// AppButton.destructive(label: l10n.kCancelRide, onPressed: _cancel);
/// AppButton.secondary(label: l10n.kContinueWithGoogle, icon: Assets.svgs.google.svg(), onPressed: _google);
/// // Side by side:
/// Row(children: [Expanded(child: AppButton.secondary(..., expand: false)), AppSpacing.hGapMd, Expanded(...)]);
/// ```
///
/// - `onPressed: null` = disabled (dimmed, not tappable).
/// - [isLoading] shows a spinner in place of the label and blocks taps.
/// - [icon] is a provided asset widget (icons are never added from code).
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.height = AppSizes.buttonHeightLg,
    super.key,
  });

  const AppButton.primary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.height = AppSizes.buttonHeightLg,
    super.key,
  }) : variant = AppButtonVariant.primary;

  const AppButton.destructive({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.height = AppSizes.buttonHeightLg,
    super.key,
  }) : variant = AppButtonVariant.destructive;

  const AppButton.secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.height = AppSizes.buttonHeightLg,
    super.key,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.success({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.height = AppSizes.buttonHeightLg,
    super.key,
  }) : variant = AppButtonVariant.success;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// Leading icon (a provided asset widget), sized to [AppSizes.iconSm] (20).
  final Widget? icon;
  final bool isLoading;

  /// Full width when true; otherwise as wide as its content (wrap in
  /// `Expanded` to share a row).
  final bool expand;

  /// Defaults to [AppSizes.buttonHeightLg]; social buttons pass
  /// [AppSizes.socialButtonHeight].
  final double height;

  bool get _enabled => onPressed != null;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground, border) = switch (variant) {
      AppButtonVariant.primary => (colors.primary, colors.onPrimary, null),
      AppButtonVariant.destructive => (colors.error, colors.onError, null),
      AppButtonVariant.success => (colors.secondary, colors.onSecondary, null),
      AppButtonVariant.secondary => (
        colors.surfaceContainerHighest,
        colors.onSurface,
        colors.outlineVariant,
      ),
    };

    final content = AppAnimatedSwitcher(
      child: isLoading
          ? AppLoadingIndicator(
              key: const ValueKey<bool>(true),
              color: foreground,
            )
          : Row(
              key: const ValueKey<bool>(false),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  IconTheme(
                    data: IconThemeData(
                      color: foreground,
                      size: AppSizes.iconSm,
                    ),
                    child: SizedBox.square(
                      dimension: AppSizes.iconSm,
                      child: icon,
                    ),
                  ),
                  AppSpacing.hGapSmd,
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.button.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
    );

    final button = Container(
      height: height,
      width: expand ? double.infinity : null,
      padding: AppSpacing.hLg,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.button,
        border: border == null
            ? null
            : Border.all(color: border, width: AppSizes.borderThin),
      ),
      child: content,
    );

    return Opacity(
      opacity: _enabled ? 1 : AppOpacity.disabledContent,
      child: MergeSemantics(
        child: PressableContainer(
          onTap: _enabled && !isLoading ? onPressed : null,
          semanticLabel: isLoading ? label : null,
          child: button,
        ),
      ),
    );
  }
}
