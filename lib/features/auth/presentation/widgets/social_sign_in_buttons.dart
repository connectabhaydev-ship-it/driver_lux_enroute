import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';

/// Apple + Google sign-in buttons (design: Welcome = full width, stacked;
/// Login = side by side). Sign-in packages are pending approval, so a tap
/// shows "coming soon".
class SocialSignInButtons extends StatelessWidget {
  const SocialSignInButtons({
    required this.appleKey,
    required this.googleKey,
    this.compact = false,
    super.key,
  });

  final Key appleKey;
  final Key googleKey;

  /// Side by side with short labels ("Apple" / "Google").
  final bool compact;

  void _comingSoon(BuildContext context) =>
      alertService.showAlert(context.l10n.kComingSoon);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final apple = AppButton.secondary(
      key: appleKey,
      label: compact ? l10n.kApple : l10n.kContinueWithApple,
      icon: UniversalImage(path: Assets.svgs.apple.path),
      expand: !compact,
      height: AppSizes.socialButtonHeight,
      onPressed: () => _comingSoon(context),
    );
    final google = AppButton.secondary(
      key: googleKey,
      label: compact ? l10n.kGoogle : l10n.kContinueWithGoogle,
      icon: UniversalImage(path: Assets.svgs.google.path),
      expand: !compact,
      height: AppSizes.socialButtonHeight,
      onPressed: () => _comingSoon(context),
    );
    return compact
        ? Row(
            children: [
              Expanded(child: apple),
              AppSpacing.hGapMd,
              Expanded(child: google),
            ],
          )
        : Column(children: [apple, AppSpacing.vGapMd, google]);
  }
}
