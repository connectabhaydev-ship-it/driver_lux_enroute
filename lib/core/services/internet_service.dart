import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../constants/constants.dart';
import '../localization/app_l10n.dart';
import 'alert_service/base_alert_service.dart';

/// Tracks network connectivity. `DioApiService` rejects requests while
/// [isConnected] is false. Shows an alert when the connection drops or returns.
class InternetService {
  InternetService(
    this._alertService, {
    required String reachabilityUrl,
    Connectivity? connectivity,
  }) : _reachability = Uri.tryParse(reachabilityUrl),
       _connectivity = connectivity ?? Connectivity();

  /// The API host, probed before "back online" shows: a network type
  /// (Wi-Fi, mobile) doesn't guarantee internet access.
  final Uri? _reachability;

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

  /// True once the offline alert was shown, so "back online" only follows
  /// a real drop, never the first check at launch.
  bool _offlineShown = false;

  /// Waits for the status to settle before alerting (see
  /// [AppConstants.connectivityAlertDelay]).
  Timer? _alertTimer;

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
    _alertTimer?.cancel();
    _alertTimer = Timer(
      AppConstants.connectivityAlertDelay,
      () => unawaited(_alert()),
    );
  }

  /// Alerts the settled status: offline once, and "back online" only after
  /// an offline alert was shown.
  Future<void> _alert() async {
    if (isConnected) {
      if (!_offlineShown || !await _isReachable()) return;
      if (!isConnected || !_offlineShown) return; // changed while probing
      _offlineShown = false;
      _alertService.showSuccessMessage(appL10n.kYouAreOnline);
    } else {
      if (_offlineShown) return;
      _offlineShown = true;
      _alertService.showErrorMessage(
        appL10n.kYouAreOffline,
        dismissDirection: DismissDirection.none,
      );
    }
  }

  /// Opens (and closes) a TCP connection to the API host. Without a usable
  /// host it trusts the network type.
  Future<bool> _isReachable() async {
    final uri = _reachability;
    if (uri == null || uri.host.isEmpty) return true;
    try {
      final socket = await Socket.connect(
        uri.host,
        uri.port,
        timeout: AppConstants.reachabilityTimeout,
      );
      socket.destroy();
      return true;
    } on Object {
      return false;
    }
  }

  bool _hasConnection(List<ConnectivityResult> results) =>
      results.isNotEmpty && !results.contains(ConnectivityResult.none);

  Future<void> dispose() async {
    _alertTimer?.cancel();
    await _subscription?.cancel();
    await _changes.close();
    await _networkChanges.close();
  }
}
