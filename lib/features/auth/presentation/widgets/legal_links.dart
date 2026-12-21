import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../static_pages/presentation/screens/static_page_screen.dart';

/// "Terms and Conditions · Privacy Policy" opening the backend's static pages in
/// the in-app web page.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  /// Opens a backend static page in the in-app web page.
  static void open(BuildContext context, StaticPage page) =>
      context.push(StaticPageScreen.routeName, extra: page);

  @override
  Widget build(BuildContext context) {
    final gray = context.colors.onSurfaceVariant;
    final style = context.text.bodyMedium;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        AppTextLink(
          key: AuthWidgetKeys.termsLink,
          text: context.l10n.kTermsAndConditions,
          color: gray,
          style: style,
          onTap: () => open(context, StaticPage.termsAndConditions),
        ),
        Text(AppStrings.dotSeparator, style: style?.copyWith(color: gray)),
        AppTextLink(
          key: AuthWidgetKeys.privacyLink,
          text: context.l10n.kPrivacyPolicy,
          color: gray,
          style: style,
          onTap: () => open(context, StaticPage.privacyPolicy),
        ),
      ],
    );
  }
}
