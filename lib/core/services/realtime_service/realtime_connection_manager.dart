import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../constants/realtime_constants.dart';
import '../../enums/realtime_qos.dart';
import '../auth_service/base_auth_service.dart';
import '../internet_service.dart';
import '../logger_service/app_logger.dart';
import 'base_realtime_service.dart';

/// Keeps the realtime connection in step with the session and the app:
/// - signed in → connect; signed out → disconnect (stops retrying);
/// - back in the foreground → connect, or a fresh connection after
///   [RealtimeConstants.resumeReconnectAfter] away (the socket may be dead);
/// - network back → retry now instead of waiting for the backoff;
/// - foreground / background → `{ userId, isOnline }` on the chat status
///   topic, so the server marks waiting messages delivered.
///
/// Started once from `bootstrap`, after DI.
class RealtimeConnectionManager {
  RealtimeConnectionManager(this._realtime, this._auth, this._internet);

  final BaseRealtimeService _realtime;
  final BaseAuthService _auth;
  final InternetService _internet;

  AppLifecycleListener? _lifecycle;
  StreamSubscription<bool>? _network;
  StreamSubscription<bool>? _connection;
  DateTime? _backgroundedAt;
  bool _foreground = true;

  static const String _tag = 'MQTT';

  void start() {
    if (_lifecycle != null || !_realtime.isEnabled) return;
    _auth.authState.addListener(_onAuthChanged);
    _lifecycle = AppLifecycleListener(
      onResume: _onResume,
      onPause: _onBackground,
    );
    _network = _internet.onStatusChanged
        .where((online) => online)
        .listen((_) => _realtime.retryNow());
    // Every (re)connect tells the server where the app stands.
    _connection = _realtime.connectionChanges
        .where((connected) => connected)
        .listen((_) => _publishPresence(online: _foreground));
    AppLogger.debug('Connection manager started', tag: _tag);
    _onAuthChanged();
  }

  void _onAuthChanged() {
    AppLogger.debug(
      _auth.isAuthenticated ? 'Signed in: connecting' : 'Signed out: closing',
      tag: _tag,
    );
    if (_auth.isAuthenticated) {
      unawaited(_realtime.connect());
    } else {
      unawaited(_realtime.disconnect());
    }
  }

  void _onResume() {
    _foreground = true;
    final away = _backgroundedAt;
    _backgroundedAt = null;
    if (!_auth.isAuthenticated) return;
    final stale =
        away != null &&
        DateTime.now().difference(away) >=
            RealtimeConstants.resumeReconnectAfter;
    AppLogger.debug(
      'Resumed${stale ? ' after ${RealtimeConstants.resumeReconnectAfter.inMinutes}+ min: fresh connection' : ''}',
      tag: _tag,
    );
    if (stale) {
      unawaited(_realtime.reconnect());
    } else if (_realtime.isConnected) {
      _publishPresence(online: true);
    } else {
      unawaited(_realtime.connect());
    }
  }

  void _onBackground() {
    if (!_foreground) return;
    _foreground = false;
    _backgroundedAt = DateTime.now();
    _publishPresence(online: false);
  }

  void _publishPresence({required bool online}) {
    final userId = _auth.userId;
    if (userId == null) return;
    AppLogger.debug('Presence: ${online ? 'online' : 'offline'}', tag: _tag);
    _realtime.publish(_realtime.topics.chatStatus, {
      'userId': userId,
      'isOnline': online,
    }, qos: RealtimeQos.atLeastOnce);
  }

  Future<void> dispose() async {
    _auth.authState.removeListener(_onAuthChanged);
    _lifecycle?.dispose();
    _lifecycle = null;
    await _network?.cancel();
    await _connection?.cancel();
  }
}
