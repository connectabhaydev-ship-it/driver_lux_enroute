import '../localization/l10n/app_localizations.dart';

/// Card network of a saved card (`cardScheme` in the cards API).
/// UI text: [CardSchemeX].
enum CardScheme {
  visa,
  mastercard,
  amex,
  discover,
  other;

  /// The API value (`visa`, `mastercard`, `amex`, `discover`, `other`).
  String get apiValue => name;

  /// Parses an API value or a Stripe brand (`Visa`, `MasterCard`,
  /// `AmericanExpress` …); anything unknown is [other].
  static CardScheme fromName(String? value) {
    final key = (value ?? '').toLowerCase().replaceAll(_nonLetters, '');
    return switch (key) {
      'visa' => visa,
      'mastercard' => mastercard,
      'amex' || 'americanexpress' => amex,
      'discover' => discover,
      _ => other,
    };
  }

  static final _nonLetters = RegExp('[^a-z]');
}

/// UI text for [CardScheme].
extension CardSchemeX on CardScheme {
  /// "Visa", "Mastercard", "American Express", "Discover", "Card".
  String label(AppLocalizations l10n) => switch (this) {
    CardScheme.visa => l10n.kCardSchemeVisa,
    CardScheme.mastercard => l10n.kCardSchemeMastercard,
    CardScheme.amex => l10n.kCardSchemeAmex,
    CardScheme.discover => l10n.kCardSchemeDiscover,
    CardScheme.other => l10n.kCardSchemeOther,
  };
}
