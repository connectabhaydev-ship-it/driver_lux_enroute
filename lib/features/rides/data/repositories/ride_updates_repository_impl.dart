import 'dart:async';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/notification_service/notification_service.dart';
import '../../domain/entities/ride_update.dart';
import '../../domain/repositories/ride_updates_repository.dart';
import '../../domain/repositories/rides_repository.dart';

/// [RideUpdatesRepository] fed by pushes ([BaseNotificationService.pushes]).
/// It listens from creation (DI, before the launch push is handled), so a
/// tap that opened the app still marks the list stale ([takeMissed]).
///
/// - A change (`driverAssigned`, `rideHoursExtended`, `rideDestUpdated`) →
///   the ride is fetched (`GET /api/booking?bookingId=`), never trusted from
///   the push. A ride the driver can't see any more is a removal.
/// - A removal (`rideCancelledToDriver`, `rideCancelledToAdmin`,
///   `rideOfferClosed`) → no call. A list not open reloads when it opens.
///
/// No list listening: it reloads when it opens ([takeMissed]). A new offer is
/// still fetched for [offerUpdates], at once or when something listens to it.
class RideUpdatesRepositoryImpl implements RideUpdatesRepository {
  RideUpdatesRepositoryImpl(this._rides, BaseNotificationService pushes) {
    _pushSub = pushes.pushes.listen(_onPush);
  }

  final RidesRepository _rides;
  late final StreamSubscription<PushNotificationModel> _pushSub;
  final StreamController<RideUpdate> _updates =
      StreamController<RideUpdate>.broadcast();
  late final StreamController<RideUpdate> _offerUpdates =
      StreamController<RideUpdate>.broadcast(onListen: _fetchMissedOffers);

  /// Offers pushed while nothing listened to [offerUpdates].
  final Set<String> _missedOffers = {};

  /// The running fetch per ride id.
  final Set<String> _running = {};

  /// Ids that changed again while their fetch ran: fetched once more after.
  final Set<String> _stale = {};
  bool _missed = false;

  static const String _tag = 'RideUpdates';

  @override
  Stream<RideUpdate> get updates => _updates.stream;

  @override
  Stream<RideUpdate> get offerUpdates => _offerUpdates.stream;

  @override
  bool takeMissed() {
    final missed = _missed;
    _missed = false;
    return missed;
  }

  void _onPush(PushNotificationModel push) {
    final rideId = push.bookingId;
    if (rideId == null || !push.type.isRideUpdate) return;
    final listOpen = _updates.hasListener;
    if (!listOpen) _missed = true;
    if (push.removalReason case final reason?) {
      _missedOffers.remove(rideId);
      publish(RideRemoved(rideId, reason));
      return;
    }
    if (!listOpen) {
      if (push.type != PushNotificationType.driverAssigned) return;
      if (!_offerUpdates.hasListener) {
        _missedOffers.add(rideId);
        return;
      }
    }
    recheck(rideId);
  }

  void _fetchMissedOffers() {
    final ids = [..._missedOffers];
    _missedOffers.clear();
    ids.forEach(recheck);
  }

  @override
  void recheck(String rideId) {
    // A fetch already running may predate this change: fetch once more after.
    if (!_running.add(rideId)) {
      _stale.add(rideId);
      return;
    }
    unawaited(_fetch(rideId));
  }

  Future<void> _fetch(String rideId) async {
    final result = await _rides.getRide(rideId);
    _running.remove(rideId);
    result.fold(
      (e) =>
          AppLogger.warning('Ride $rideId refresh failed', tag: _tag, error: e),
      (ride) => publish(
        ride == null
            ? RideRemoved(rideId, RideRemovalReason.unavailable)
            : RideChanged(ride),
      ),
    );
    if (_stale.remove(rideId) && _running.add(rideId)) {
      await _fetch(rideId);
    }
  }

  @override
  void publish(RideUpdate update) {
    if (!_updates.isClosed) _updates.add(update);
    if (!_offerUpdates.isClosed) _offerUpdates.add(update);
  }

  /// Stops listening and closes both streams (GetIt calls it on reset).
  Future<void> dispose() async {
    await _pushSub.cancel();
    await _updates.close();
    await _offerUpdates.close();
  }
}
