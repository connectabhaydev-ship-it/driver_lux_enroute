import 'package:meta/meta.dart';

import '../../constants/realtime_constants.dart';
import '../../constants/tracking_constants.dart';
import '../../utils/geo_utils.dart';
import 'location_fix.dart';

/// Which of the driver's own fixes move their car on the map: the same
/// rules the customer app applies to the driver's published location.
@immutable
abstract final class LocationFixFilter {
  const LocationFixFilter._();

  /// The fix to show after [last] (null: none yet), or null to keep [last]:
  /// - invalid fixes (`0,0`, NaN, out of range) and ones less accurate than
  ///   [RealtimeConstants.maxFixAccuracyMeters] are dropped;
  /// - a move under [TrackingConstants.jitterMeters] is GPS noise (a
  ///   repeated fix too);
  /// - the time stamp is not compared: the device delivers its own fixes in
  ///   order, and mock-location apps send stale or repeated times (a
  ///   replayed route keeps its recorded ones), which froze the car;
  /// - a fix without a heading faces the way the car moved; a stopped car
  ///   gets no heading, so the map keeps its last one.
  static LocationFix? next(LocationFix? last, LocationFix fix) {
    if (!isUsable(fix)) return null;
    if (last == null) return fix;
    if (GeoUtils.distance(last.point, fix.point) <
        TrackingConstants.jitterMeters) {
      return null;
    }
    return fix.withHeading(
      fix.isStopped
          ? null
          : _validHeading(fix.heading) ??
                GeoUtils.bearing(last.point, fix.point),
    );
  }

  /// A valid point read accurately enough to show.
  static bool isUsable(LocationFix fix) =>
      GeoUtils.isValid(fix.point) &&
      (fix.accuracy ?? 0) <= RealtimeConstants.maxFixAccuracyMeters;

  static double? _validHeading(double? heading) =>
      heading != null && heading.isFinite ? heading : null;
}
