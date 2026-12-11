import '../localization/l10n/app_localizations.dart';

/// A static page the backend hosts (`GET /api/webview/:status`). UI text:
/// [StaticPageX].
enum StaticPage {
  termsAndConditions('termsNConditions'),
  privacyPolicy('privacyPolicy'),
  copyright('copyRight'),
  help('help'),
  refundPolicy('refundPolicy'),
  disclaimer('disclaimer');

  const StaticPage(this.apiValue);

  /// The `:status` path value the API expects.
  final String apiValue;
}

/// UI text for [StaticPage].
extension StaticPageX on StaticPage {
  /// The page's title, shown in the web page app bar.
  String title(AppLocalizations l10n) => switch (this) {
    StaticPage.termsAndConditions => l10n.kTermsOfService,
    StaticPage.privacyPolicy => l10n.kPrivacyPolicy,
    StaticPage.copyright => l10n.kCopyright,
    StaticPage.help => l10n.kHelp,
    StaticPage.refundPolicy => l10n.kRefundPolicy,
    StaticPage.disclaimer => l10n.kDisclaimer,
  };
}
