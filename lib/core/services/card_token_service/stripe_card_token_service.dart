import 'package:flutter_stripe/flutter_stripe.dart';

import '../../../config/env/environment_config.dart';
import '../../enums/enums.dart';
import '../../localization/app_l10n.dart';
import '../../network/network.dart';
import 'base_card_token_service.dart';
import 'card_token.dart';

/// [BaseCardTokenService] backed by the Stripe SDK. The SDK is set up on
/// first use (publishable key from `STRIPE_PUBLISHABLE_KEY`), not at startup.
class StripeCardTokenService implements BaseCardTokenService {
  Future<void>? _ready;

  Future<void> _init() async {
    Stripe.publishableKey = EnvironmentConfig.instance.stripePublishableKey;
    await Stripe.instance.applySettings();
  }

  @override
  Future<CardToken> createCardToken(CardTokenRequest card) async {
    try {
      final ready = _ready ??= _init();
      try {
        await ready;
      } on Object {
        _ready = null; // A failed set-up is retried on the next call.
        rethrow;
      }
      await Stripe.instance.dangerouslyUpdateCardDetails(
        CardDetails(
          number: card.number,
          cvc: card.cvc,
          expirationMonth: card.expiryMonth,
          expirationYear: card.expiryYear,
        ),
      );
      final token = await Stripe.instance.createToken(
        CreateTokenParams.card(params: CardTokenParams(name: card.holderName)),
      );
      final data = token.card;
      return CardToken(
        id: token.id,
        scheme: CardScheme.fromName(data?.brand),
        funding: CardFunding.tryParse(data?.funding),
        last4: data?.last4,
        expiryMonth: data?.expMonth ?? card.expiryMonth,
        expiryYear: data?.expYear ?? card.expiryYear,
      );
    } on StripeException catch (e) {
      throw BadRequestException(
        e.error.localizedMessage ??
            e.error.message ??
            appL10n.kSomethingWentWrong,
      );
    } on StripeConfigException {
      throw BadRequestException(appL10n.kSomethingWentWrong);
    }
  }
}
