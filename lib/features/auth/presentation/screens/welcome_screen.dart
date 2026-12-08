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
    return AppScaffold(
      key: AuthWidgetKeys.welcomePage,
      padded: false,
      overlayStyle: AppSystemUi.light,
      // Full bleed, behind the status and navigation bars.
      background: Stack(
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
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Design: logo near the top, tagline under it.
                AppSpacing.vGapXxl,
                // TODO(icon): logo with white "Enroute" for the dark photo
                // (design); the provided logos have dark text.
                UniversalImage(
                  path: Assets.images.appLogo.path,
                  height: AppSizes.authLogo,
                  semanticLabel: EnvironmentConfig.instance.appName,
                ),
                AppSpacing.vGapSmd,
                Text(
                  l10n.kDriverWelcomeTagline,
                  key: AuthWidgetKeys.welcomeTaglineText,
                  textAlign: TextAlign.center,
                  // Design: 14 / 500, line height 100%, white at 50%.
                  style: context.text.labelLarge?.copyWith(
                    height: AppTextStyles.solidLineHeight,
                    color: colors.onPrimary.withValues(
                      alpha: AppOpacity.halfEmphasis,
                    ),
                  ),
                ).withPadding(AppSpacing.taglineHorizontal),
                const Spacer(),
                // Design: inset white card with all corners rounded.
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.welcomeCard,
                  ),
                  child: Padding(
                    padding: AppSpacing.allLg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppButton.secondary(
                          key: AuthWidgetKeys.welcomeEmailButton,
                          label: l10n.kContinueWithEmail,
                          icon: UniversalImage(path: Assets.svgs.email.path),
                          height: AppSizes.socialButtonHeight,
                          onPressed: () => context.push(LoginScreen.routeName),
                        ),
                        AppSpacing.vGapMd,
                        AppDividerText(text: l10n.kOr)
                            .withPadding(AppSpacing.hLg),
                        AppSpacing.vGapMd,
                        const SocialSignInButtons(
                          appleKey: AuthWidgetKeys.welcomeAppleButton,
                          googleKey: AuthWidgetKeys.welcomeGoogleButton,
                        ),
                        AppSpacing.vGapMd,
                        AppRichTextLink(
                          key: AuthWidgetKeys.welcomeSignUpLink,
                          text: l10n.kNewToLuxEnroute,
                          linkText: l10n.kSignUp,
                          onTap: () => context.push(SignUpScreen.routeName),
                        ),
                      ],
                    ),
                  ),
                ).withPadding(AppSpacing.allMd),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
