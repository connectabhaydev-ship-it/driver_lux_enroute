part of 'driver_details_cubit.dart';

@immutable
class DriverDetailsState extends Equatable {
  const DriverDetailsState({
    this.driver,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.photoStatus = ApiStatus.initial,
  });

  final DriverEntity? driver;

  /// The edit form's save.
  final ApiStatus apiStatus;
  final String? errorMessage;

  /// The server's readable message after an update (`''` when it only said
  /// "Success").
  final String? successMessage;

  /// Profile photo upload + save, kept apart from [apiStatus] so a photo
  /// change never triggers the edit form's save handling.
  final ApiStatus photoStatus;

  DriverDetailsState copyWith({
    DriverEntity? driver,
    ApiStatus? apiStatus,
    String? errorMessage,
    String? successMessage,
    ApiStatus? photoStatus,
    bool clearError = false,
    bool clearSuccessMessage = false,
  }) => DriverDetailsState(
    driver: driver ?? this.driver,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    successMessage: clearSuccessMessage
        ? null
        : successMessage ?? this.successMessage,
    photoStatus: photoStatus ?? this.photoStatus,
  );

  @override
  List<Object?> get props => [
    driver,
    apiStatus,
    errorMessage,
    successMessage,
    photoStatus,
  ];
}
