import 'dart:async';

import 'package:driver_lux_enroute/core/services/services.dart';

/// Permissions as a test sets them: [allowed] answers a ride step, and
/// [asking] (when set) keeps the dashboard's requests open.
class FakeDriverPermissionService implements BaseDriverPermissionService {
  bool allowed = true;
  Completer<void>? asking;

  /// Calls of [requestAll] and [ensureForRide].
  int requests = 0;
  int rideChecks = 0;

  @override
  Future<void> get settled => asking?.future ?? Future<void>.value();

  @override
  Future<void> requestAll() {
    requests++;
    return settled;
  }

  @override
  Future<bool> ensureForRide() async {
    rideChecks++;
    return allowed;
  }
}
