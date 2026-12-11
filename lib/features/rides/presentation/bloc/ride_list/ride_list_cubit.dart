import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/constants/constants.dart';
import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../data/models/ride_model.dart';
import '../../../domain/entities/ride.dart';
import '../../../domain/entities/ride_page.dart';
import '../../../domain/entities/ride_update.dart';
import '../ride_assignment/ride_assignment_cubit.dart';

part 'ride_list_state.dart';

/// A list of the driver's rides (`GET /api/booking`), page by page; a
/// subclass says which rides through [fetchPage]. The first page is cached so
/// the list opens with the last one; it's fetched on first open only without
/// a cache. Pull to refresh reloads the first page silently (shown rides
/// stay; a failure is a toast); scrolling to the end loads the next page. A
/// ride gone from the list (cancelled) is removed locally, without a refetch.
abstract class RideListCubit extends HydratedCubit<RideListState> {
  RideListCubit() : super(const RideListState());

  /// The page of rides starting at [offset].
  @protected
  Future<Either<Exception, RidePage>> fetchPage({int offset = 0});

  /// First open: fetches only when nothing is cached.
  Future<void> load() async {
    if (state.rides != null) return;
    await refresh();
  }

  /// Pull to refresh: the first page again, replacing the loaded pages.
  Future<void> refresh() async {
    if (state.apiStatus.isLoading) return;
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final result = await fetchPage();
    if (isClosed) return;
    result.fold(
      (e) => emit(
        state.copyWith(
          apiStatus: ApiStatus.error,
          errorMessage: _message(e),
          // A failed first load shows the empty state instead of a skeleton.
          rides: state.rides ?? const [],
        ),
      ),
      (page) => emit(
        state.copyWith(
          rides: page.rides,
          totalCount: page.totalCount,
          apiStatus: ApiStatus.success,
          // A page still loading belongs to the old list.
          loadingMore: false,
        ),
      ),
    );
  }

  /// The next page, appended (rides already shown are skipped). A failure
  /// keeps the list and is a toast; scrolling again retries.
  Future<void> loadMore() async {
    final rides = state.rides;
    if (rides == null || !state.hasMore || state.isBusy) return;
    emit(state.copyWith(loadingMore: true, clearError: true));
    final result = await fetchPage(offset: rides.length);
    // A refresh replaced the list meanwhile: this page is stale.
    if (isClosed || !state.loadingMore) return;
    result.fold(
      (e) =>
          emit(state.copyWith(loadingMore: false, errorMessage: _message(e))),
      (page) {
        final shown = {for (final r in rides) r.id};
        emit(
          state.copyWith(
            rides: [
              ...rides,
              for (final r in page.rides)
                if (!shown.contains(r.id)) r,
            ],
            // An empty page means the server has no more, whatever it counts.
            totalCount: page.rides.isEmpty ? rides.length : page.totalCount,
            loadingMore: false,
          ),
        );
      },
    );
  }

  /// Drops [rideId] after it was cancelled.
  void remove(String rideId) {
    final rides = [...?state.rides];
    final before = rides.length;
    rides.removeWhere((r) => r.id == rideId);
    if (rides.length == before) return;
    emit(
      state.copyWith(
        rides: rides,
        totalCount: state.totalCount > 0 ? state.totalCount - 1 : 0,
      ),
    );
  }

  /// Puts [ride] in place of the loaded ride with the same id (e.g. an offer
  /// the driver just accepted), without a refetch.
  void replace(Ride ride) {
    final rides = state.rides;
    if (rides == null || !rides.any((r) => r.id == ride.id)) return;
    emit(
      state.copyWith(
        rides: [for (final r in rides) r.id == ride.id ? ride : r],
      ),
    );
  }

  /// Shows the driver's answer from Ride Request / Ride Details without a
  /// refetch: an accepted offer stays (updated); a rejected offer or a
  /// cancelled ride leaves the list.
  void applyAnswer(RideAssignmentState answer) {
    final ride = answer.ride;
    if (ride == null || !answer.apiStatus.isSuccess) return;
    switch (answer.answeredRide) {
      case final accepted?:
        // Reloads the list if the offer ran out (and left it) meanwhile.
        applyUpdate(RideChanged(accepted));
      case null:
        remove(ride.id);
    }
  }

  /// Shows a status step from Active Ride without a refetch: a completed
  /// ride leaves the list, any other step replaces the ride.
  void applyProgress(Ride ride) =>
      ride.status == BookingStatus.completed ? remove(ride.id) : replace(ride);

  /// Shows a change from a push or from the driver's answer in the offer
  /// dialog: a removed, declined or finished ride leaves; a changed ride
  /// replaces its row, and a ride not listed yet (a new offer) reloads the
  /// first page silently so it lands in its place.
  void applyUpdate(RideUpdate update) {
    switch (update) {
      case RideRemoved(:final rideId):
        remove(rideId);
      case RideChanged(:final ride) when !(ride.tripStatus?.isUpcoming ?? true):
        remove(ride.id);
      case RideChanged(:final ride):
        if (state.rides?.any((r) => r.id == ride.id) ?? false) {
          replace(ride);
        } else if (state.rides != null) {
          unawaited(refresh());
        }
    }
  }

  static String? _message(Exception e) =>
      e is RequestCancelledException ? null : e.toString();

  /// Restores the first page and the total (no status or error); null on bad
  /// data.
  @override
  RideListState? fromJson(Map<String, dynamic> json) {
    try {
      final rides = RideModel.listFromJson(json['rides']);
      return RideListState(
        rides: rides,
        totalCount: (json['totalCount'] as num?)?.toInt() ?? rides.length,
      );
    } on Object {
      return null;
    }
  }

  /// Only the first page is cached, so the cache stays small.
  @override
  Map<String, dynamic>? toJson(RideListState state) {
    final rides = state.rides;
    if (rides == null) return null;
    return {
      'rides': [
        for (final r in rides.take(AppConstants.defaultPageSize))
          RideModel.fromEntity(r).toJson(),
      ],
      'totalCount': state.totalCount,
    };
  }
}
