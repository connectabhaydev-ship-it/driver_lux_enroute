import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/constants/constants.dart';
import '../../../../../core/network/network.dart';
import '../../../domain/entities/ride.dart';
import '../../../domain/use_cases/rides_use_case.dart';

part 'rate_rider_state.dart';

/// Rate Rider after a completed ride (`POST /api/rating/driver`): stars
/// (0–5) and optional remarks, or Skip.
// cache: off — a one-off form, nothing to restore
class RateRiderCubit extends Cubit<RateRiderState> {
  RateRiderCubit({required this._ride, required RidesUseCase ridesUseCase})
    : _rides = ridesUseCase,
      super(const RateRiderState());

  final Ride _ride;
  final RidesUseCase _rides;

  void setRating(int rating) => emit(
    RateRiderState(rating: rating.clamp(0, AppConstants.ratingMaxStars)),
  );

  Future<void> submit(String remarks) => _send(
    skipped: false,
    call: () => _rides.rateRider(_ride, rating: state.rating, remarks: remarks),
  );

  Future<void> skip() =>
      _send(skipped: true, call: () => _rides.skipRating(_ride));

  Future<void> _send({
    required bool skipped,
    required Future<Either<Exception, String>> Function() call,
  }) async {
    if (state.apiStatus.isLoading) return;
    // Clears old messages so a repeated one still toasts.
    emit(
      RateRiderState(
        rating: state.rating,
        skipped: skipped,
        apiStatus: ApiStatus.loading,
      ),
    );
    final result = await call();
    if (isClosed) return;
    emit(
      result.fold(
        (e) => RateRiderState(
          rating: state.rating,
          skipped: skipped,
          apiStatus: e is RequestCancelledException
              ? ApiStatus.initial
              : ApiStatus.error,
          errorMessage: e is RequestCancelledException ? null : e.toString(),
        ),
        (message) => RateRiderState(
          rating: state.rating,
          skipped: skipped,
          apiStatus: ApiStatus.success,
          successMessage: message,
        ),
      ),
    );
  }
}
