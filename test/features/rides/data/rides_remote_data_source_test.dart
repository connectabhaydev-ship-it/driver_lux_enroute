import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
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
}
