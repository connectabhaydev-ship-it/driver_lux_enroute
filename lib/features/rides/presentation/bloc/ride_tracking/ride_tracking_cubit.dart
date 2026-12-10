import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/constants/constants.dart';
import '../../../../../core/services/location_service/base_location_service.dart';
import '../../../../../core/services/location_service/geo_point.dart';
import '../../../../../core/services/logger_service/logger_service.dart';
import '../../../../../core/services/realtime_service/base_location_sharing.dart';

part 'ride_tracking_state.dart';

/// The driver's position on Active Ride and, while the trip is on, its GPS
/// trail (sent with `completed`, the server computes the miles from it).
/// Cached per ride ([id]) so a restart mid-trip keeps the trail; only the
/// trail is stored. Points keep coming in the background (location sharing
/// runs the background mode) but not once the app is killed.
class RideTrackingCubit extends HydratedCubit<RideTrackingState> {
  RideTrackingCubit({
    required this.rideId,
    required BaseLocationService locationService,
    required BaseLocationSharing locationSharing,
  }) : _location = locationService,
       _sharing = locationSharing,
       super(RideTrackingState(position: locationService.cachedLocation));

  final String rideId;
  final BaseLocationService _location;
  final BaseLocationSharing _sharing;

  StreamSubscription<GeoPoint>? _positions;
  bool _recording = false;

  static const String _tag = 'RideTracking';

  @override
  String get id => rideId;

  /// Follows the driver's position (once; later calls only switch
  /// recording) and adds each point to the trail while [recording]. The
  /// shared location carries this ride ([BaseLocationSharing.bookingId]).
  void track({required bool recording}) {
    _recording = recording;
    _sharing.bookingId = rideId;
    _positions ??= _location
        .positions(distanceFilter: AppConstants.rideTrailDistanceFilter)
        .listen(
          _onPosition,
          onError: (Object e, StackTrace s) => AppLogger.warning(
            'Position updates failed',
            tag: _tag,
            error: e,
            stackTrace: s,
          ),
        );
  }

  void _onPosition(GeoPoint point) => emit(
    RideTrackingState(
      position: point,
      trail: _recording ? [...state.trail, point] : state.trail,
    ),
  );

  /// Stops following, deletes the stored trail and unlinks the shared
  /// location from this ride (the trip is completed, or the ride left the
  /// driver).
  Future<void> finish() async {
    _recording = false;
    if (_sharing.bookingId == rideId) _sharing.bookingId = '';
    await _positions?.cancel();
    _positions = null;
    emit(RideTrackingState(position: state.position));
    await clear();
  }

  @override
  Future<void> close() async {
    await _positions?.cancel();
    return super.close();
  }

  @override
  RideTrackingState? fromJson(Map<String, dynamic> json) {
    final points = json['trail'];
    if (points is! List) return null;
    try {
      return RideTrackingState(
        position: _location.cachedLocation,
        trail: [
          for (final p in points)
            GeoPoint.fromJson(Map<String, dynamic>.from(p as Map)),
        ],
      );
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(RideTrackingState state) => {
    'trail': [for (final p in state.trail) p.toJson()],
  };
}
