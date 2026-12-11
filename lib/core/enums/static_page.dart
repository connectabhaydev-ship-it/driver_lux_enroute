import '../localization/l10n/app_localizations.dart';

/// A static page the backend hosts (`GET /api/webview?status=`). UI text:
/// [StaticPageX].
enum StaticPage {
  termsAndConditions('termsNConditions'),
  privacyPolicy('privacyPolicy'),
  copyright('copyRight'),
  help('help'),
  refundPolicy('refundPolicy'),
  disclaimer('disclaimer');

  const StaticPage(this.apiValue);

  /// The API's `status` value.
  final String apiValue;

  /// Null for a value this app doesn't know.
  static StaticPage? fromApi(String? value) {
    for (final page in values) {
      if (page.apiValue == value) return page;
    }
    return null;
  }
}

/// UI text for [StaticPage].
extension StaticPageX on StaticPage {
  /// The page's title, shown in the web page app bar.
  String title(AppLocalizations l10n) => switch (this) {
    StaticPage.termsAndConditions => l10n.kTermsAndConditions,
    StaticPage.privacyPolicy => l10n.kPrivacyPolicy,
    StaticPage.copyright => l10n.kCopyright,
    StaticPage.help => l10n.kHelp,
    StaticPage.refundPolicy => l10n.kRefundPolicy,
    StaticPage.disclaimer => l10n.kDisclaimer,
  };
}
