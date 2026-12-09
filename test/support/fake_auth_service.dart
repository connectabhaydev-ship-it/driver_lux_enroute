import 'package:driver_lux_enroute/core/services/auth_service/base_auth_service.dart';
import 'package:flutter/foundation.dart';

/// In-memory [BaseAuthService] with controllable refresh behaviour.
class FakeAuthService implements BaseAuthService {
  FakeAuthService({this.token, this.refreshedToken, this.userId});

  @override
  String? userId;

  @override
  String? token;

  /// Token set by [refreshToken]; null makes refresh fail.
  String? refreshedToken;

  @override
  final ValueNotifier<bool> authState = ValueNotifier(false);

  int refreshCalls = 0;
  int clearSessionCalls = 0;

  @override
  bool get isAuthenticated => token != null;

  @override
  Future<void> init() async {}

  @override
  Future<bool> refreshToken() async {
    refreshCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (refreshedToken == null) return false;
    token = refreshedToken;
    return true;
  }

  @override
  Future<void> clearSession() async {
    clearSessionCalls++;
    token = null;
  }
}
