import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// How the rider paid for a ride: the card and the charge's status.
@immutable
class RidePayment extends Equatable {
  const RidePayment({
    this.cardId,
    this.maskedCard,
    this.cardScheme,
    this.nameOnCard,
    this.expiryMonth,
    this.expiryYear,
    this.paymentMethodId,
    this.servicePaymentId,
    this.stripeId,
    this.paymentStatus,
    this.initialCaptureSuccess = false,
    this.transactionStatus,
    this.transactionStatusForTip,
  });

  final String? cardId;

  /// `XXXX-XXXX-XXXX-4242`.
  final String? maskedCard;

  /// Null without a card.
  final CardScheme? cardScheme;
  final String? nameOnCard;
  final int? expiryMonth;
  final int? expiryYear;

  /// Payment provider ids.
  final String? paymentMethodId;
  final String? servicePaymentId;
  final String? stripeId;

  /// Null when missing or unknown.
  final PaymentStatus? paymentStatus;
  final bool initialCaptureSuccess;
  final TransactionStatus? transactionStatus;
  final TipStatus? transactionStatusForTip;

  @override
  List<Object?> get props => [
    cardId,
    maskedCard,
    cardScheme,
    nameOnCard,
    expiryMonth,
    expiryYear,
    paymentMethodId,
    servicePaymentId,
    stripeId,
    paymentStatus,
    initialCaptureSuccess,
    transactionStatus,
    transactionStatusForTip,
  ];
}
