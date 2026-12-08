import '../utils/enum_utils.dart';

/// Whether a booking's payment is settled (`transactionStatus`).
enum TransactionStatus {
  /// Default: the ride isn't completed or cancelled yet.
  pending,

  /// The fare or cancellation fee was charged, or nothing was due.
  completed,

  /// A charge was due but the card couldn't be charged; money is still owed.
  failure;

  /// The API value, or null when unknown.
  static TransactionStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);
}
