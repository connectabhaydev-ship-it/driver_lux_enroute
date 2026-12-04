import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/env/environment_config.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import 'welcome_screen.dart';

/// Last sign-up screen: the account waits for admin review, so the driver
/// is not signed in. Go Home returns to Welcome.
class SignUpCompletedScreen extends StatelessWidget {
  const SignUpCompletedScreen({super.key});

  static const String routeName = '/sign-up-completed';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      // Back would reopen the finished sign-up; Go Home is the way out.
      canPop: false,
      child: AppScaffold(
        key: AuthWidgetKeys.signUpCompletedPage,
        scrollable: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppSpacing.vGapXxxl,
            UniversalImage(
              path: Assets.images.authFormLogo.path,
              height: AppSizes.authLogo,
              semanticLabel: EnvironmentConfig.instance.appName,
            ),
            AppSpacing.vGapXl,
            Text(
              l10n.kSignUpCompletedTitle,
              key: AuthWidgetKeys.signUpCompletedTitleText,
              textAlign: TextAlign.center,
              style: context.text.headlineSmall,
            ),
            AppSpacing.vGapSmd,
            Text(
              l10n.kSignUpCompletedMessage,
              key: AuthWidgetKeys.signUpCompletedMessageText,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            AppSpacing.vGapXl,
            AppButton.primary(
              key: AuthWidgetKeys.signUpCompletedGoHomeButton,
              label: l10n.kGoHome,
              onPressed: () => context.go(WelcomeScreen.routeName),
            ),
          ],
        ),
      ),
    );
  }
}
