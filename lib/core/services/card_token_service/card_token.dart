import 'package:meta/meta.dart';

import '../../enums/enums.dart';

/// Card details typed by the user, sent only to the payment provider to be
/// tokenized. Never stored, logged or sent to our API.
@immutable
class CardTokenRequest {
  const CardTokenRequest({
    required this.number,
    required this.cvc,
    required this.expiryMonth,
    required this.expiryYear,
    this.holderName,
  });

  /// Digits only.
  final String number;
  final String cvc;
  final int expiryMonth;
  final int expiryYear;
  final String? holderName;

  /// Keeps the card number and CVC out of logs and error reports.
  @override
  String toString() => 'CardTokenRequest(****)';
}

/// A single-use card token from the payment provider, plus the safe card
/// details it reports (network, funding, last four, expiry).
@immutable
class CardToken {
  const CardToken({
    required this.id,
    required this.scheme,
    this.funding,
    this.last4,
    this.expiryMonth,
    this.expiryYear,
  });

  /// `tok_…`
  final String id;
  final CardScheme scheme;
  final CardFunding? funding;
  final String? last4;
  final int? expiryMonth;
  final int? expiryYear;
}
