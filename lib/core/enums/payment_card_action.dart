import '../localization/l10n/app_localizations.dart';

/// A finished action on a saved card (Profile → Payment), so its success
/// toast can fall back to the right text when the server sends only
/// "Success".
enum PaymentCardAction { remove, setDefault }

/// Fallback success text for [PaymentCardAction].
extension PaymentCardActionX on PaymentCardAction {
  String successLabel(AppLocalizations l10n) => switch (this) {
    PaymentCardAction.remove => l10n.kCardRemoved,
    PaymentCardAction.setDefault => l10n.kDefaultCardSet,
  };
}
