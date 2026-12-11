import '../localization/l10n/app_localizations.dart';
import '../utils/enum_utils.dart';

/// Where a booking's driver assignment stands (`driverStatus`).
enum DriverStatus {
  assignmentPending,
  assigned,
  accept,
  reject,
  cancel;

  /// An open offer: the driver hasn't accepted or rejected it yet.
  bool get isOffer => this == assigned;

  /// The driver turned the ride down or gave it up: it isn't theirs.
  bool get isDeclined => this == reject || this == cancel;

  /// The API value, or null when unknown.
  static DriverStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);
}

extension DriverStatusX on DriverStatus {
  /// The toast after the driver sends this answer, when the server sends no
  /// readable message.
  String doneMessage(AppLocalizations l10n) => switch (this) {
    DriverStatus.accept => l10n.kRideAccepted,
    DriverStatus.reject => l10n.kRideRejected,
    DriverStatus.cancel ||
    DriverStatus.assigned ||
    DriverStatus.assignmentPending => l10n.kRideCancelled,
  };
}
