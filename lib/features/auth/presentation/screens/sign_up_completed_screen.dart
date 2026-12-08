import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/env/environment_config.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import 'login_screen.dart';

/// Last sign-up screen: the account waits for admin review, so the driver
/// is not signed in. Back to login opens Login.
class SignUpCompletedScreen extends StatelessWidget {
  const SignUpCompletedScreen({super.key});

  static const String routeName = '/sign-up-completed';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      // Back would reopen the finished sign-up; Back to login is the way out.
      canPop: false,
      child: AppScaffold(
        key: AuthWidgetKeys.signUpCompletedPage,
        scrollable: true,
        centered: true,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UniversalImage(
              path: Assets.images.authFormLogo.path,
              height: AppSizes.authLogo,
              semanticLabel: EnvironmentConfig.instance.appName,
            ),
            AppSpacing.vGapXl,
            AppScreenHeader(
              title: l10n.kSignUpCompletedTitle,
              subtitle: l10n.kSignUpCompletedMessage,
              textAlign: TextAlign.center,
              gap: AppSpacing.vGapSmd,
              titleKey: AuthWidgetKeys.signUpCompletedTitleText,
              subtitleKey: AuthWidgetKeys.signUpCompletedMessageText,
            ),
            AppSpacing.vGapXl,
            AppButton.primary(
              key: AuthWidgetKeys.signUpCompletedGoHomeButton,
              label: l10n.kBackToLogin,
              onPressed: () => context.go(LoginScreen.routeName),
            ),
          ],
        ),
      ),
    );
  }
}
