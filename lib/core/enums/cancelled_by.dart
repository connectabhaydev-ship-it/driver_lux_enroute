import '../localization/l10n/app_localizations.dart';
import '../utils/enum_utils.dart';

/// Who cancelled a booking (`cancelledBy`). Null when the booking isn't
/// cancelled: the API sends `""` (or nothing) until then.
enum CancelledBy {
  /// The rider.
  user,

  /// The driver (this app's user).
  driver,
  admin,

  /// Cancelled automatically: no driver accepted in time, or the ride
  /// wasn't started within 2 hours of pickup (no charge to the rider).
  system;

  /// The API value, or null when empty, missing or unknown.
  static CancelledBy? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);
}

/// UI text for [CancelledBy].
extension CancelledByX on CancelledBy {
  /// "Rider", "You", "Lux Enroute support", "Cancelled automatically"
  /// (the API's reason row says why).
  String label(AppLocalizations l10n) => switch (this) {
    CancelledBy.user => l10n.kCancelledByRider,
    CancelledBy.driver => l10n.kCancelledByYou,
    CancelledBy.admin => l10n.kCancelledBySupport,
    CancelledBy.system => l10n.kCancelledBySystem,
  };
}
