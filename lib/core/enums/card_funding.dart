import '../localization/l10n/app_localizations.dart';

/// Funding type of a card (`cardType` in the add-card API).
/// UI text: [CardFundingX].
enum CardFunding {
  credit,
  debit;

  /// The API value (`credit`, `debit`).
  String get apiValue => name;

  /// Parses an API value or Stripe funding (`credit`, `debit`); null when
  /// it is neither (prepaid, unknown).
  static CardFunding? tryParse(String? value) =>
      values.asNameMap()[value?.toLowerCase()];
}

/// UI text for [CardFunding].
extension CardFundingX on CardFunding {
  String label(AppLocalizations l10n) => switch (this) {
    CardFunding.credit => l10n.kCardFundingCredit,
    CardFunding.debit => l10n.kCardFundingDebit,
  };
}
