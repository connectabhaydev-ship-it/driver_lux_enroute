import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/app_motion.dart';

/// Cross-fades between children — use when a region changes what it shows
/// (loading → content → error, empty → list, one value → another).
///
/// Give each child a distinct `key` (or a different widget type) so the
/// switch is detected. With "reduce motion" on, the change is instant.
class AppAnimatedSwitcher extends StatelessWidget {
  const AppAnimatedSwitcher({
    required this.child,
    this.duration = AppMotion.fast,
    super.key,
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : duration,
    switchInCurve: AppMotion.enter,
    switchOutCurve: AppMotion.exit,
    child: child,
  );
}
