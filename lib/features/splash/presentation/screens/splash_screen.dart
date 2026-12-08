import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/env/environment_config.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../generated/assets.gen.dart';

/// Matches the native splash exactly (black, logo centred at the same size),
/// so the hand-over from the native launch screen is seamless.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const String routeName = '/splash';

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        key: SplashWidgetKeys.page,
        backgroundColor: AppColors.splashBackground,
        body: Center(
          child: Semantics(
            key: SplashWidgetKeys.appNameText,
            label: EnvironmentConfig.instance.appName,
            image: true,
            child: Assets.icLauncher.launcherIcon.image(
              width: AppSizes.splashLogo,
              height: AppSizes.splashLogo,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
