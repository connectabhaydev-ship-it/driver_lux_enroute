import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../motion/motion.dart';
import '../../widget_keys/widget_keys.dart';
import '../app_loading_indicator.dart';
import '../universal_image.dart';

/// Full-screen blocking loader: blurred, dimmed backdrop and a white card
/// with the app logo inside a yellow spinner ring, and [message] (default
/// "Please wait") under it. Taps, tapping outside and the
/// device back button are all blocked until it's hidden.
///
/// ```dart
/// final hide = AppLoadingOverlay.show(context);
/// await work();
/// hide();
/// ```
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({this.message, super.key});

  final String? message;

  /// Pushes the overlay on the root navigator and returns a callback that
  /// removes it (safe to call more than once, or after the route is gone).
  static VoidCallback show(BuildContext context, {String? message}) {
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      useSafeArea: false,
      builder: (_) => AppLoadingOverlay(message: message),
    );
    unawaited(navigator.push(route));
    return () {
      if (route.isActive) navigator.removeRoute(route);
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = message ?? context.l10n.kPleaseWait;
    return PopScope(
      canPop: false,
      child: BackdropFilter(
        key: CommonWidgetKeys.loadingOverlay,
        filter: ImageFilter.blur(
          sigmaX: AppSizes.backdropBlur,
          sigmaY: AppSizes.backdropBlur,
        ),
        child: ColoredBox(
          color: colors.scrim.withValues(alpha: AppOpacity.scrim),
          child: Center(
            child: EntranceAnimation(
              child: Semantics(
                liveRegion: true,
                label: label,
                excludeSemantics: true,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.dialog,
                    boxShadow: AppElevation.shadows(
                      AppElevation.dialog,
                      colors.shadow,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          AppLoadingIndicator(
                            size: AppLoadingSize.extraLarge,
                            color: colors.tertiary,
                            trackColor: colors.tertiary.withValues(
                              alpha: AppOpacity.dragged,
                            ),
                          ),
                          UniversalImage(
                            path: Assets.images.appLogo.path,
                            width: AppSizes.loadingOverlayLogo,
                            height: AppSizes.loadingOverlayLogo,
                          ),
                        ],
                      ),
                      AppSpacing.vGapMd,
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: context.text.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
