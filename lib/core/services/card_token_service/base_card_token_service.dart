import 'card_token.dart';

/// Turns card details into a single-use token, so the card number and CVC
/// never reach our API. Shared by every feature that saves a card.
abstract class BaseCardTokenService {
  /// Tokenizes [card]. Throws an `AppExceptions` with a readable message
  /// when the provider rejects it.
  Future<CardToken> createCardToken(CardTokenRequest card);
}
