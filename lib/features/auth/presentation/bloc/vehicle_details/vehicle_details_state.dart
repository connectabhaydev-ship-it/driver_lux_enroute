part of 'vehicle_details_bloc.dart';

@immutable
class VehicleDetailsState extends Equatable {
  const VehicleDetailsState({
    this.vehicleType,
    this.documents = const {},
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.message,
  });

  final VehicleType? vehicleType;

  /// Picked local image per document.
  final Map<DriverDocument, String> documents;
  final ApiStatus apiStatus;
  final String? errorMessage;

  /// Server message after registering (shown as a success toast).
  final String? message;

  /// The first document without an image, in card order; null when all set.
  DriverDocument? get missingDocument {
    for (final document in DriverDocument.values) {
      if (!documents.containsKey(document)) return document;
    }
    return null;
  }

  VehicleDetailsState copyWith({
    VehicleType? vehicleType,
    Map<DriverDocument, String>? documents,
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
    String? message,
    bool clearMessage = false,
  }) => VehicleDetailsState(
    vehicleType: vehicleType ?? this.vehicleType,
    documents: documents ?? this.documents,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    message: clearMessage ? null : message ?? this.message,
  );

  @override
  List<Object?> get props => [
    vehicleType,
    documents,
    apiStatus,
    errorMessage,
    message,
  ];
}
