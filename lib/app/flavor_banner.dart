import 'package:material_ui/material_ui.dart';

import '../config/env/app_environment.dart';
import '../core/widget_keys/widget_keys.dart';

/// Corner ribbon showing the flavor (DEV / STAGING) over every screen.
/// Production shows nothing. Yellow (`tertiary`), bottom-right, for both.
class FlavorBanner extends StatelessWidget {
  const FlavorBanner({
    required this.environment,
    required this.child,
    super.key,
  });

  final AppEnvironment environment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final label = environment.bannerLabel;
    if (label == null) return child;

    final colors = Theme.of(context).colorScheme;

    return Banner(
      key: CommonWidgetKeys.flavorBanner,
      message: label,
      location: BannerLocation.bottomEnd,
      color: colors.tertiary,
      textStyle: Theme.of(context).textTheme.labelSmall!
          .copyWith(color: colors.onTertiary, fontWeight: FontWeight.w700),
      child: child,
    );
  }
}
