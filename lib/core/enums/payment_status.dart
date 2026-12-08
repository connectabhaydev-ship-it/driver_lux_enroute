import '../utils/enum_utils.dart';

/// The card hold for a booking (`paymentStatus`). Missing on very old
/// bookings.
enum PaymentStatus {
  /// The estimate is held on the card.
  hold('hold'),

  /// The fare or the cancellation fee was taken from the card. The API
  /// spells it `captureSuccessfull`.
  captured('captureSuccessfull'),

  /// Taking the fare or the cancellation fee failed; money is still owed.
  captureFailed('captureFailed');

  const PaymentStatus(this.apiKey);

  final String apiKey;

  /// The API value, or null when missing or unknown.
  static PaymentStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.apiKey);
}
