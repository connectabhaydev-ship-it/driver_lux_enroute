import '../utils/enum_utils.dart';

/// The rider's refund after a cancellation (`refundStatus`). Only meaningful
/// once a booking is cancelled.
enum RefundStatus {
  /// Default: the booking isn't cancelled.
  noRefund('noRefund'),

  /// Cancelled without a fee; the whole hold was released.
  refunded('refunded'),

  /// Cancelled with a fee (`cancellationCharges`), so no full refund. Sent as
  /// `failed`, but it is not an error.
  feeCharged('failed');

  const RefundStatus(this.apiKey);

  final String apiKey;

  /// The API value, or null when unknown.
  static RefundStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.apiKey);
}
