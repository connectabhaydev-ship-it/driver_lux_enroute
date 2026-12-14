import '../location_service/geo_point.dart';
import 'driving_route.dart';
import 'place_address.dart';
import 'place_suggestion.dart';

/// Addresses, place search and driving routes. Resolve with
/// `getIt<BaseMapsService>()`. Failures throw `AppExceptions`.
abstract interface class BaseMapsService {
  /// The address at [point] (map pin), or null when there is none.
  Future<PlaceAddress?> addressAt(GeoPoint point);

  /// Places matching [query], biased towards [near].
  Future<List<PlaceSuggestion>> search(String query, {GeoPoint? near});

  /// Name, address and position of a [PlaceSuggestion.placeId].
  Future<PlaceAddress?> place(String placeId);

  /// Driving route from [from] to [to]: path, distance and drive time
  /// ([DrivingRoute.none] when no route is found).
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to);
}
