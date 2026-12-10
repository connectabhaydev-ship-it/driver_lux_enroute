import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const a = GeoPoint(30.7, 76.7);
  const b = GeoPoint(30.8, 76.8);

  test('ComputeRouteRequestModel sends a high-quality driving route', () {
    expect(const ComputeRouteRequestModel(origin: a, destination: b).toJson(), {
      'origin': {
        'location': {'latLng': a.toJson()},
      },
      'destination': {
        'location': {'latLng': b.toJson()},
      },
      'travelMode': 'DRIVE',
      'polylineQuality': 'HIGH_QUALITY',
    });
  });

  test('PlaceAutocompleteRequestModel biases only when near is given', () {
    expect(const PlaceAutocompleteRequestModel(input: 'x').toJson(), {
      'input': 'x',
    });
    final json = const PlaceAutocompleteRequestModel(
      input: 'x',
      near: a,
    ).toJson();
    expect(json['locationBias'], {
      'circle': {'center': a.toJson(), 'radius': 30000.0},
    });
  });
}
