import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/features/rides/data/data_sources/remote/rides_remote_data_source.dart';
import 'package:driver_lux_enroute/features/rides/data/models/ride_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'booking_list_fixture.dart';

/// Answers `PUT` with [body] and records the sent body.
class _FakeApiService implements ApiService {
  _FakeApiService(this.body);

  final Object? body;
  Object? sent;

  @override
  Future<dynamic> putApiService({
    required String url,
    required Object? body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    sent = body;
    return this.body;
  }

  @override
  Future<dynamic> postApiService({
    required String url,
    Object? body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    sent = body;
    return this.body;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  // Trimmed from a real `driverStatus: cancel` answer.
  const cancelResponse = <String, dynamic>{
    'statusCode': 200,
    'message': 'Success',
    'data': {
      'booking': {
        '_id': '6b17d0a799a0e37eaeca182d',
        'bookingId': '6b17d0a799a0e37eaeca182d',
        'ticketId': 'YOEBQWM3',
        'type': 'pickupDropOff',
        'status': 'scheduled',
        'scheduledEpoch': 1797508800,
        'driverId': '',
        'isDriverAllocated': false,
        'driverStatus': 'cancel',
        'driverStatusModifiedOn': 1796799797,
        'dispatchStatus': 'manual',
        'dispatchRound': 3,
        'cardScheme': 'visa',
        'paymentStatus': 'hold',
        'userDetails': {
          '_id': '6b17cfff99a0e37eaeca164e',
          'firstName': 'jack news',
          'avgRating': 0,
        },
      },
    },
  };

  test(
    'cancel returns the updated booking and no message for "Success"',
    () async {
      final api = _FakeApiService(cancelResponse);
      final result = await RidesRemoteDataSourceImpl(api).updateAssignment(
        rideId: '6b17d0a799a0e37eaeca182d',
        status: DriverStatus.cancel,
      );

      expect(api.sent, {
        'bookingId': '6b17d0a799a0e37eaeca182d',
        'driverStatus': 'cancel',
      });
      expect(result.message, isEmpty);
      final ride = result.ride!;
      expect(ride.id, '6b17d0a799a0e37eaeca182d');
      expect(ride.ticketId, 'YOEBQWM3');
      expect(ride.dispatch.driverStatus, DriverStatus.cancel);
      expect(ride.dispatch.dispatchStatus, DispatchStatus.manual);
      expect(ride.rider?.firstName, 'jack news');
    },
  );

  test('accept returns the booking allocated to this driver', () async {
    final booking =
        Map<String, dynamic>.of(
          (cancelResponse['data']! as Map)['booking'] as Map<String, dynamic>,
        )..addAll({
          'driverId': '6ab66180b6adc8d13518aa91',
          'driverAllocatedAt': 1796800029,
          'isDriverAllocated': true,
          'driverStatus': 'accept',
          'isDefaultBooking': true,
        });
    final result =
        await RidesRemoteDataSourceImpl(
          _FakeApiService({
            'statusCode': 200,
            'message': 'Success',
            'data': {'booking': booking},
          }),
        ).updateAssignment(
          rideId: booking['_id'] as String,
          status: DriverStatus.accept,
        );

    final ride = result.ride!;
    expect(ride.dispatch.driverStatus, DriverStatus.accept);
    expect(ride.dispatch.driverId, '6ab66180b6adc8d13518aa91');
    expect(ride.dispatch.isDriverAllocated, isTrue);
    expect(ride.dispatch.driverAllocatedAt, isNotNull);
    expect(ride.isRequest, isFalse);
    expect(ride.isDefaultBooking, isTrue);
  });

  test('an update answer keeps the list-only details it lacks', () {
    final listed = RideModel.fromJson(
      ((bookingListResponse['data']! as Map)['bookingList'] as List).single
          as Map<String, dynamic>,
    )!;
    final answer = RideModel.fromJson(
      (cancelResponse['data']! as Map)['booking'] as Map<String, dynamic>,
    )!;

    final merged = answer.withListDetailsFrom(listed);

    expect(merged.dispatch, answer.dispatch);
    expect(merged.ticketId, answer.ticketId);
    expect(merged.rider, answer.rider);
    expect(merged.driver, listed.driver);
    expect(merged.fareDetails, listed.fareDetails);
    expect(merged.cancellationBreakdown, listed.cancellationBreakdown);
    expect(merged.conversationId, listed.conversationId);
    expect(merged.ratingByDriver, listed.ratingByDriver);
  });

  test('no booking in the answer → no ride, message kept', () async {
    final result = await RidesRemoteDataSourceImpl(
      _FakeApiService(const {
        'statusCode': 200,
        'message': 'Done',
        'data': <String, dynamic>{},
      }),
    ).updateAssignment(rideId: 'b1', status: DriverStatus.reject);

    expect(result.ride, isNull);
    expect(result.message, 'Done');
  });

  // Trimmed from a real `arrived` answer (an hourly ride: no drop-off).
  const arrivedResponse = <String, dynamic>{
    'statusCode': 200,
    'message': 'Success',
    'data': {
      'booking': {
        '_id': '6b1906d17e9044e72ed0f57c',
        'bookingId': '6b1906d17e9044e72ed0f57c',
        'ticketId': '9CO6ZCZG',
        'type': 'hourly',
        'status': 'arrived',
        'scheduledEpoch': 1798711200,
        'driverArrivedAt': 1796804740,
        'waitingTimeStartAt': 1798711200,
        'freeWaitingMins': 60,
        'bookedHours': 2,
        'sourceName': 'Sector 74, Mohali',
        'sourceLocation': {'lat': 30.7063109, 'lng': 76.6847746},
        'destName': '',
        'destLocation': <String, dynamic>{},
        'driverStatus': 'accept',
        'isDriverAllocated': true,
        'driverReleaseHistory': <Object>[],
        'userDetails': {
          '_id': 'u1',
          'firstName': 'Rider',
          'mobile': '+15550100',
          'avgRating': 3,
        },
      },
    },
  };

  test('a status step sends no coordinates and parses data.booking', () async {
    final api = _FakeApiService(arrivedResponse);
    final result = await RidesRemoteDataSourceImpl(api).updateRideStatus(
      rideId: '6b1906d17e9044e72ed0f57c',
      status: BookingStatus.arrived,
    );
    expect(api.sent, {
      'bookingId': '6b1906d17e9044e72ed0f57c',
      'status': 'arrived',
    });
    final ride = result.ride!;
    expect(ride.status, BookingStatus.arrived);
    expect(ride.type, BookingType.hourly);
    expect(ride.driverArrivedAt, isNotNull);
    expect(ride.dropOff, isNull);
    expect(ride.dropOffLocation, isNull);
    expect(ride.rider?.avgRating, 3);
    expect(ride.dispatch.releaseHistory, isEmpty);
    expect(result.message, '');
  });

  test('completed sends the trail as [[lat, lng], …]', () async {
    final api = _FakeApiService(arrivedResponse);
    await RidesRemoteDataSourceImpl(api).updateRideStatus(
      rideId: 'b1',
      status: BookingStatus.completed,
      trail: const [GeoPoint(40.75, -73.98), GeoPoint(40.76, -73.97)],
    );
    expect(api.sent, {
      'bookingId': 'b1',
      'status': 'completed',
      'coordinates': [
        [40.75, -73.98],
        [40.76, -73.97],
      ],
    });
  });

  test(
    'rating the rider returns the server message; skip sends the flag',
    () async {
      final api = _FakeApiService(const {
        'statusCode': 200,
        'message': 'Success',
        'data': 'Rating submitted successfully',
      });
      final source = RidesRemoteDataSourceImpl(api);
      expect(
        await source.rateRider(rideId: 'b1', rating: 4, remarks: 'Nice ride'),
        'Rating submitted successfully',
      );
      expect(api.sent, {
        'bookingId': 'b1',
        'rating': 4,
        'remarks': 'Nice ride',
      });
      await source.rateRider(rideId: 'b1');
      expect(api.sent, {'bookingId': 'b1', 'isRatingSkippedByDriver': true});
    },
  );
}
