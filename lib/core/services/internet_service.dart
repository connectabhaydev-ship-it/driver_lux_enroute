import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../localization/app_l10n.dart';
import 'alert_service/base_alert_service.dart';

/// Tracks network connectivity. `DioApiService` rejects requests while
/// [isConnected] is false. Shows an alert when the connection drops or returns.
class InternetService {
  InternetService(this._alertService, {Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final BaseAlertService _alertService;
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final StreamController<bool> _changes = StreamController.broadcast();

  /// Each change of [isConnected] (e.g. the realtime connection retries as
  /// soon as the network returns).
  Stream<bool> get onStatusChanged => _changes.stream;

  final StreamController<void> _networkChanges = StreamController.broadcast();

  /// The network switched while staying online (Wi-Fi ↔ mobile), which
  /// [onStatusChanged] doesn't report: an open socket may now be dead.
  Stream<void> get onNetworkChanged => _networkChanges.stream;

  /// The networks of the last check, to tell a switch apart.
  Set<ConnectivityResult> _networks = const {};

  /// Starts true so a slow first check never blocks requests.
  bool isConnected = true;

  Future<InternetService> init() async {
    final results = await _connectivity.checkConnectivity();
    _networks = results.toSet();
    isConnected = _hasConnection(results);
    _subscription = _connectivity.onConnectivityChanged.listen(_onChanged);
    return this;
  }

  void _onChanged(List<ConnectivityResult> results) {
    final connected = _hasConnection(results);
    final networks = results.toSet();
    final switched =
        connected && isConnected && !setEquals(networks, _networks);
    _networks = networks;
    if (switched) _networkChanges.add(null);
    if (connected == isConnected) return;
    isConnected = connected;
    _changes.add(connected);

    if (connected) {
      _alertService.showSuccessMessage(appL10n.kYouAreOnline);
    } else {
      _alertService.showErrorMessage(
        appL10n.kYouAreOffline,
        dismissDirection: DismissDirection.none,
      );
    }
  }

  bool _hasConnection(List<ConnectivityResult> results) =>
      results.isNotEmpty && !results.contains(ConnectivityResult.none);

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _changes.close();
    await _networkChanges.close();
  }
}
