part of 'rate_rider_cubit.dart';

@immutable
class RateRiderState extends Equatable {
  const RateRiderState({
    this.rating = AppConstants.ratingMaxStars,
    this.skipped = false,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  /// Stars chosen (the design starts on all five).
  final int rating;

  /// The last send was Skip (not Submit).
  final bool skipped;
  final ApiStatus apiStatus;
  final String? errorMessage;

  /// The server's readable message; empty when it sent only "Success".
  final String? successMessage;

  @override
  List<Object?> get props => [
    rating,
    skipped,
    apiStatus,
    errorMessage,
    successMessage,
  ];
}
