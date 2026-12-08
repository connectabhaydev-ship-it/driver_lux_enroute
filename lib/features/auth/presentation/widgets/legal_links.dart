import 'package:material_ui/material_ui.dart';

import '../../../../config/env/environment_config.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/url_launcher_utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';

/// "Terms of Service · Privacy Policy" opening the env URLs outside the app.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  Future<void> _open(BuildContext context, String url) async {
    final message = context.l10n.kCouldNotOpenLink;
    if (!await UrlLauncherUtils.open(url)) {
      alertService.showErrorMessage(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = EnvironmentConfig.instance;
    final gray = context.colors.onSurfaceVariant;
    final style = context.text.bodyMedium;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        AppTextLink(
          key: AuthWidgetKeys.termsLink,
          text: context.l10n.kTermsOfService,
          color: gray,
          style: style,
          onTap: () => _open(context, config.termsUrl),
        ),
        Text(AppStrings.dotSeparator, style: style?.copyWith(color: gray)),
        AppTextLink(
          key: AuthWidgetKeys.privacyLink,
          text: context.l10n.kPrivacyPolicy,
          color: gray,
          style: style,
          onTap: () => _open(context, config.privacyUrl),
        ),
      ],
    );
  }
}
