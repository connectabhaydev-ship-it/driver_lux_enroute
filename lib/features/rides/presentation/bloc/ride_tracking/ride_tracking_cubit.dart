import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/constants/constants.dart';
import '../../../../../core/services/location_service/base_location_service.dart';
import '../../../../../core/services/location_service/geo_point.dart';
import '../../../../../core/services/location_service/location_fix.dart';
import '../../../../../core/services/location_service/location_fix_filter.dart';
import '../../../../../core/services/logger_service/logger_service.dart';
import '../../../../../core/services/realtime_service/base_location_sharing.dart';
import '../../../../../core/utils/geo_utils.dart';

part 'ride_tracking_state.dart';

/// The driver's position on Active Ride (their own GPS, filtered by
/// [LocationFixFilter]: no jitter, a heading to turn the car) and, while
/// the trip is on, its GPS trail (sent with `completed`, the server computes the miles from it).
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
       super(RideTrackingState(fix: _usable(locationService.cachedFix)));

  final String rideId;
  final BaseLocationService _location;
  final BaseLocationSharing _sharing;

  StreamSubscription<LocationFix>? _positions;
  bool _recording = false;

  static const String _tag = 'RideTracking';

  @override
  String get id => rideId;

  /// Follows the driver's position (once, or again when it had ended;
  /// later calls only switch recording) and adds each point to the trail while [recording]. The
  /// shared location carries this ride ([BaseLocationSharing.bookingId]).
  void track({required bool recording}) {
    _recording = recording;
    _sharing.bookingId = rideId;
    _positions ??= _location
        .fixes(distanceFilter: AppConstants.rideTrailDistanceFilter)
        .listen(
          _onFix,
          onError: (Object e, StackTrace s) => AppLogger.warning(
            'Position updates failed',
            tag: _tag,
            error: e,
            stackTrace: s,
          ),
          // Ended (location off): the next [track] follows again.
          onDone: () => _positions = null,
        );
  }

  /// The cached fix when it is worth showing.
  static LocationFix? _usable(LocationFix? fix) =>
      fix != null && LocationFixFilter.isUsable(fix) ? fix : null;

  /// Every valid point goes on the trail as before (the device already
  /// spaces them; `0,0` / NaN never do);
  /// the car moves only for a fix the filter accepts.
  void _onFix(LocationFix fix) {
    if (isClosed) return;
    final shown = LocationFixFilter.next(state.fix, fix);
    final record = _recording && GeoUtils.isValid(fix.point);
    if (shown == null && !record) return;
    emit(
      RideTrackingState(
        fix: shown ?? state.fix,
        trail: record ? [...state.trail, fix.point] : state.trail,
      ),
    );
  }

  /// Stops following, deletes the stored trail and unlinks the shared
  /// location from this ride (the trip is completed, or the ride left the
  /// driver).
  Future<void> finish() async {
    _recording = false;
    if (_sharing.bookingId == rideId) _sharing.bookingId = '';
    await _positions?.cancel();
    _positions = null;
    emit(RideTrackingState(fix: state.fix));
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
        fix: _usable(_location.cachedFix),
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
