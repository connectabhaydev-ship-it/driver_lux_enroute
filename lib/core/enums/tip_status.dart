import '../utils/enum_utils.dart';

/// The driver tip's payment (`transactionStatusForTip`). Not the same set as
/// [TransactionStatus]: it adds [notPaid].
enum TipStatus {
  /// Default: the rider hasn't rated or tipped yet.
  pending,

  /// The tip was charged.
  completed,

  /// Charging the tip failed.
  failure,

  /// The rider chose not to tip.
  notPaid;

  /// The API value, or null when unknown.
  static TipStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);
}
