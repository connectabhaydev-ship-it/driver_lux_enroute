import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/env/environment_config.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../widgets/social_sign_in_buttons.dart';
import 'login_screen.dart';
import 'sign_up_screen.dart';

/// First screen when signed out (design: "Register"): logo and tagline over
/// the background, sign-in options in a card at the bottom.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const String routeName = '/welcome';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    // TODO(icon): light-text logo for the dark background (design shows a
    // white "Enroute"); until provided, the regular logo.
    return AppScaffold(
      key: AuthWidgetKeys.welcomePage,
      padded: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          UniversalImage(
            path: Assets.images.welcomeScreenBg.path,
            fit: BoxFit.cover,
          ),
          // Dark fade from the top so the logo and tagline read on the photo.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [
                  colors.primary,
                  colors.primary.withValues(alpha: AppOpacity.invisible),
                ],
              ),
            ),
          ),
          CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: AppSpacing.allSm,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(),
                      UniversalImage(
                        path: Assets.images.appLogo.path,
                        height: AppSizes.authLogo,
                        semanticLabel: EnvironmentConfig.instance.appName,
                      ),
                      AppSpacing.vGapSm,
                      Text(
                        l10n.kDriverWelcomeTagline,
                        key: AuthWidgetKeys.welcomeTaglineText,
                        textAlign: TextAlign.center,
                        style: context.text.bodySmall?.copyWith(
                          color: colors.onPrimary.withValues(
                            alpha: AppOpacity.mediumEmphasis,
                          ),
                        ),
                      ).withPadding(AppSpacing.hXl),
                      const Spacer(flex: 2),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: AppRadius.rLg,
                        ),
                        child: Padding(
                          padding: AppSpacing.card,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppButton.secondary(
                                key: AuthWidgetKeys.welcomeEmailButton,
                                label: l10n.kContinueWithEmail,
                                icon: UniversalImage(
                                  path: Assets.svgs.email.path,
                                ),
                                height: AppSizes.socialButtonHeight,
                                onPressed: () =>
                                    context.push(LoginScreen.routeName),
                              ),
                              AppSpacing.vGapSmd,
                              AppDividerText(text: l10n.kOr),
                              AppSpacing.vGapSmd,
                              const SocialSignInButtons(
                                appleKey: AuthWidgetKeys.welcomeAppleButton,
                                googleKey: AuthWidgetKeys.welcomeGoogleButton,
                              ),
                              AppSpacing.vGapMd,
                              AppRichTextLink(
                                key: AuthWidgetKeys.welcomeSignUpLink,
                                text: l10n.kNewToLuxEnroute,
                                linkText: l10n.kSignUp,
                                onTap: () =>
                                    context.push(SignUpScreen.routeName),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
