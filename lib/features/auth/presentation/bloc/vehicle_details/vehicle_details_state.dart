part of 'vehicle_details_bloc.dart';

@immutable
class VehicleDetailsState extends Equatable {
  const VehicleDetailsState({
    this.vehicleType,
    this.documents = const {},
    this.documentUrls = const {},
    this.expiries = const {},
    this.hasAirportPermit = false,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.message,
  });

  /// Optional in the API.
  final VehicleType? vehicleType;

  /// Picked local image per document.
  final Map<DriverDocument, String> documents;

  /// Already uploaded image URL per document (Settings → Vehicle Details).
  final Map<DriverDocument, String> documentUrls;

  /// Picked expiry date per document.
  final Map<DriverDocument, DateTime> expiries;

  /// `isAirportImage`: shows the airport permit card.
  final bool hasAirportPermit;
  final ApiStatus apiStatus;
  final String? errorMessage;

  /// Server message after registering or saving (shown as a success toast;
  /// `''` when it only says "Success").
  final String? message;

  /// Whether [document] needs an image before Continue: the API's required
  /// documents, plus the airport permit once ticked.
  bool isRequired(DriverDocument document) =>
      document.isRequired || (document.isAirportPermit && hasAirportPermit);

  /// Whether [document] is required but has no image.
  bool isMissing(DriverDocument document) =>
      isRequired(document) &&
      !documents.containsKey(document) &&
      !documentUrls.containsKey(document);

  /// The first required document without an image, in card order; null when
  /// all are set.
  DriverDocument? get missingDocument {
    for (final document in DriverDocument.values) {
      if (isMissing(document)) return document;
    }
    return null;
  }

  /// The images to upload: the permit only while it is ticked.
  Map<DriverDocument, String> get sentDocuments => {
    for (final entry in documents.entries)
      if (!entry.key.isAirportPermit || hasAirportPermit)
        entry.key: entry.value,
  };

  VehicleDetailsState copyWith({
    VehicleType? vehicleType,
    Map<DriverDocument, String>? documents,
    Map<DriverDocument, String>? documentUrls,
    Map<DriverDocument, DateTime>? expiries,
    bool? hasAirportPermit,
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
    String? message,
    bool clearMessage = false,
  }) => VehicleDetailsState(
    vehicleType: vehicleType ?? this.vehicleType,
    documents: documents ?? this.documents,
    documentUrls: documentUrls ?? this.documentUrls,
    expiries: expiries ?? this.expiries,
    hasAirportPermit: hasAirportPermit ?? this.hasAirportPermit,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    message: clearMessage ? null : message ?? this.message,
  );

  @override
  List<Object?> get props => [
    vehicleType,
    documents,
    documentUrls,
    expiries,
    hasAirportPermit,
    apiStatus,
    errorMessage,
    message,
  ];
}
