import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride.dart';
import 'package:driver_lux_enroute/features/rides/domain/entities/ride_dispatch.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/rate_rider/rate_rider_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_progress/ride_progress_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_tracking/ride_tracking_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/fake_map_services.dart';
import '../../../support/fake_rides_repository.dart';
import '../../../support/in_memory_hydrated_storage.dart';

void main() {
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  const pickup = GeoPoint(40.75, -73.98);
  const dropOff = GeoPoint(40.76, -73.97);
  Ride ride(
    BookingStatus status, {
    BookingType type = BookingType.pointToPoint,
  }) => Ride(
    id: 'b1',
    type: type,
    status: status,
    pickupLocation: pickup,
    dropOffLocation: dropOff,
    dispatch: const RideDispatch(driverStatus: DriverStatus.accept),
  );

  group('RideProgressCubit', () {
    test('moves one step at a time and updates the ride locally', () async {
      final repo = FakeRidesRepository();
      final cubit = RideProgressCubit(
        ride: ride(BookingStatus.scheduled),
        ridesUseCase: RidesUseCase(repo),
      );
      await cubit.advance();
      await cubit.advance();
      await cubit.advance();
      expect(repo.calls, [
        'status:enRoute:b1',
        'status:arrived:b1',
        'status:onTrip:b1',
      ]);
      expect(cubit.state.ride.status, BookingStatus.onTrip);
      expect(cubit.state.apiStatus, ApiStatus.success);
      expect(cubit.state.nextStep, BookingStatus.completed);
      expect(repo.lastTrail, isNull);
      await cubit.close();
    });

    test('a failure keeps the ride on its status', () async {
      final repo = FakeRidesRepository(error: Exception('offline'));
      final cubit = RideProgressCubit(
        ride: ride(BookingStatus.enRoute),
        ridesUseCase: RidesUseCase(repo),
      );
      await cubit.advance();
      expect(cubit.state.ride.status, BookingStatus.enRoute);
      expect(cubit.state.apiStatus, ApiStatus.error);
      expect(cubit.state.errorMessage, isNotNull);
      await cubit.close();
    });

    test(
      'completed sends the trail, framed by pickup / drop-off when short',
      () async {
        final repo = FakeRidesRepository();
        const a = GeoPoint(40.751, -73.981);
        const b = GeoPoint(40.755, -73.975);

        var cubit = RideProgressCubit(
          ride: ride(BookingStatus.onTrip),
          ridesUseCase: RidesUseCase(repo),
        );
        await cubit.advance(trail: const [a, b]);
        expect(repo.lastTrail, [a, b]);
        expect(cubit.state.ride.status, BookingStatus.completed);
        expect(cubit.state.nextStep, isNull);
        await cubit.close();

        cubit = RideProgressCubit(
          ride: ride(BookingStatus.onTrip),
          ridesUseCase: RidesUseCase(repo),
        );
        await cubit.advance(trail: const [a]);
        expect(repo.lastTrail, [pickup, a, dropOff]);
        await cubit.close();

        // Hourly rides send no coordinates.
        cubit = RideProgressCubit(
          ride: ride(BookingStatus.onTrip, type: BookingType.hourly),
          ridesUseCase: RidesUseCase(repo),
        );
        await cubit.advance(trail: const [a, b]);
        expect(repo.lastTrail, isNull);
        await cubit.close();
      },
    );
  });

  group('RideTrackingCubit', () {
    test(
      'records the trail only while recording, restores it, then clears',
      () async {
        var cubit = RideTrackingCubit(
          rideId: 'b1',
          locationService: FakeLocationService(),
          locationSharing: FakeLocationSharing(),
        )..track(recording: false);
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.position, FakeLocationService.here);
        expect(cubit.state.trail, isEmpty);
        await cubit.close();

        cubit = RideTrackingCubit(
          rideId: 'b1',
          locationService: FakeLocationService(),
          locationSharing: FakeLocationSharing(),
        )..track(recording: true);
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.trail, [FakeLocationService.here]);
        await cubit.close();

        // A restart mid-trip keeps the trail.
        cubit = RideTrackingCubit(
          rideId: 'b1',
          locationService: FakeLocationService(),
          locationSharing: FakeLocationSharing(),
        );
        expect(cubit.state.trail, [FakeLocationService.here]);
        await cubit.finish();
        expect(cubit.state.trail, isEmpty);
        await cubit.close();
      },
    );
  });

  test('RideTrackingCubit records once location is allowed after a '
      'refusal', () async {
    final location = FakeLocationService(point: null);
    final cubit = RideTrackingCubit(
      rideId: 'refused',
      locationService: location,
      locationSharing: FakeLocationSharing(),
    )..track(recording: false);
    await Future<void>.delayed(Duration.zero);
    location.point = FakeLocationService.here;
    cubit.track(recording: true);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.trail, [FakeLocationService.here]);
    await cubit.close();
  });

  group('RateRiderCubit', () {
    test('submits the stars and remarks, or skips', () async {
      final repo = FakeRidesRepository();
      final cubit = RateRiderCubit(
        ride: ride(BookingStatus.completed),
        ridesUseCase: RidesUseCase(repo),
      );
      expect(cubit.state.rating, 5);
      cubit.setRating(4);
      await cubit.submit('  Polite  ');
      expect(cubit.state.apiStatus, ApiStatus.success);
      expect(cubit.state.skipped, isFalse);
      await cubit.skip();
      expect(cubit.state.skipped, isTrue);
      expect(repo.calls, ['rate:4:b1', 'rate:skip:b1']);
      await cubit.close();
    });
  });
}
