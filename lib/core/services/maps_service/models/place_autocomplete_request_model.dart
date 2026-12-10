import 'package:meta/meta.dart';

import '../../../network/constants/google_maps_endpoints.dart';
import '../../location_service/geo_point.dart';

/// Body of the Places API (New) `places:autocomplete` call: suggestions for
/// [input], biased to [GoogleMapsEndpoints.searchBiasRadius] around [near].
@immutable
class PlaceAutocompleteRequestModel {
  const PlaceAutocompleteRequestModel({required this.input, this.near});

  final String input;
  final GeoPoint? near;

  Map<String, dynamic> toJson() => {
    'input': input,
    if (near case final near?)
      'locationBias': {
        'circle': {
          'center': near.toJson(),
          'radius': GoogleMapsEndpoints.searchBiasRadius,
        },
      },
  };
}
