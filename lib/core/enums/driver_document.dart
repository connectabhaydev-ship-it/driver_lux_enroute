import '../localization/l10n/app_localizations.dart';

/// An image a driver uploads with their account (sign-up → Vehicle Details,
/// later Settings → Vehicle Details). Every one is required by
/// `POST /api/driver`; [apiKey] is its body field, sent as the uploaded URL.
enum DriverDocument {
  profilePic,
  drivingLicense,
  vehicleRegistrationImage,
  insuranceImage,
  tcpCertificate,
  idCardInsurance,
  vehicleInspection;

  /// The register / profile field holding the image URL.
  String get apiKey => name;
}

/// UI text for [DriverDocument].
extension DriverDocumentX on DriverDocument {
  /// The card title ("Driving License", "Vehicle Insurance" …).
  String label(AppLocalizations l10n) => switch (this) {
    DriverDocument.profilePic => l10n.kProfilePhoto,
    DriverDocument.drivingLicense => l10n.kDrivingLicense,
    DriverDocument.vehicleRegistrationImage => l10n.kVehicleRegistration,
    DriverDocument.insuranceImage => l10n.kVehicleInsurance,
    DriverDocument.tcpCertificate => l10n.kTcpCertificate,
    DriverDocument.idCardInsurance => l10n.kIdCardInsurance,
    DriverDocument.vehicleInspection => l10n.kVehicleInspection,
  };
}
