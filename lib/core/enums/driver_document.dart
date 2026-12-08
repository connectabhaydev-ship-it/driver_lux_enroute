import '../constants/app_constants.dart';
import '../localization/l10n/app_localizations.dart';
import '../utils/date_time_utils.dart';

/// An image a driver uploads with their account (sign-up → Vehicle Details,
/// later Settings → Vehicle Details). [apiKey] is its `POST /api/driver`
/// field, sent as the uploaded URL; [isRequired] follows the API doc.
/// Declared in Vehicle Details' card order (vehicle, registration,
/// insurance, driver, inspection, airport).
enum DriverDocument {
  profilePic,
  vehicleImage,
  vehicleRegistrationImage,
  insuranceImage,
  idCardInsurance,
  drivingLicense,
  tcpCertificate,
  vehicleInspection,
  airportImage;

  /// The register / profile field holding the image URL.
  String get apiKey => name;

  /// Required by `POST /api/driver`; the others are optional
  /// ([airportImage] is needed once the driver says they have a permit).
  bool get isRequired => switch (this) {
    profilePic ||
    drivingLicense ||
    tcpCertificate ||
    idCardInsurance ||
    vehicleInspection => true,
    vehicleImage ||
    vehicleRegistrationImage ||
    insuranceImage ||
    airportImage => false,
  };

  /// The API field of this document's expiry date (`MM-DD-YYYY`); null
  /// when it has none.
  String? get expiryApiKey => switch (this) {
    drivingLicense => 'drivingLicenseExpiry',
    vehicleRegistrationImage => 'vehicleRegistrationExpiry',
    insuranceImage => 'insuranceExpiry',
    _ => null,
  };

  /// Picked on the Sign up screen (the photo), not on Vehicle Details.
  bool get isPickedOnSignUp => this == profilePic;

  /// The airport permit, shown only after `isAirportImage` is ticked.
  bool get isAirportPermit => this == airportImage;
}

/// UI text for [DriverDocument].
extension DriverDocumentX on DriverDocument {
  /// The card title ("Driving License", "Vehicle Insurance" …).
  String label(AppLocalizations l10n) => switch (this) {
    DriverDocument.profilePic => l10n.kProfilePhoto,
    DriverDocument.vehicleImage => l10n.kVehiclePhoto,
    DriverDocument.drivingLicense => l10n.kDrivingLicense,
    DriverDocument.vehicleRegistrationImage => l10n.kVehicleRegistration,
    DriverDocument.insuranceImage => l10n.kVehicleInsurance,
    DriverDocument.tcpCertificate => l10n.kTcpCertificate,
    DriverDocument.idCardInsurance => l10n.kIdCardInsurance,
    DriverDocument.vehicleInspection => l10n.kVehicleInspection,
    DriverDocument.airportImage => l10n.kAirportPermit,
  };

  /// The expiry field's title ("Driving License Expiry Date" …).
  String expiryLabel(AppLocalizations l10n) =>
      l10n.kDocumentExpiryDate(label(l10n));
}

/// Request-body fields for uploaded document URLs (`POST` / `PUT
/// /api/driver`): `{apiKey: url}`.
extension DriverDocumentUrlsX on Map<DriverDocument, String> {
  Map<String, String> get toApiFields => {
    for (final MapEntry(:key, :value) in entries) key.apiKey: value,
  };
}

/// Request-body fields for expiry dates: `{expiryApiKey: MM-DD-YYYY}`;
/// documents without an expiry field are skipped.
extension DriverDocumentExpiriesX on Map<DriverDocument, DateTime> {
  Map<String, String> get toApiFields => {
    for (final MapEntry(:key, :value) in entries)
      ?key.expiryApiKey: DateTimeUtils.format(
        value,
        AppConstants.driverDocumentDatePattern,
      ),
  };
}
