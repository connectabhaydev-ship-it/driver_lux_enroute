import 'package:flutter/foundation.dart';

/// Session contract used by the network layer and routing.
///
/// The implementation (`AuthService`) belongs with the authentication feature:
/// it owns the login entity, persists it via `BaseStorageService` (secure) and
/// decides where to route after login / logout. Add entity-specific members
/// (user, saveLoginData …) when that feature is built.
abstract class BaseAuthService {
  /// Signed-in state; the router listens to it to redirect on sign-in / out.
  ValueListenable<bool> get authState;

  /// Loads a persisted session. Called once during DI setup.
  Future<void> init();

  bool get isAuthenticated;

  /// The signed-in account's id (realtime client id, chat sender); null
  /// when signed out.
  String? get userId;

  /// Token added to every request by `AuthTokenInterceptor`, if not null.
  String? get token;

  /// Gets a new access token and stores it, so [token] returns the new value.
  /// Returns false if refresh is not supported or the refresh token is invalid.
  ///
  /// Called by `UnauthorizedInterceptor` on a 401. It **must not** go through
  /// `ApiService` (that request would hit the same interceptor and wait on
  /// itself) — use a separate bare `Dio` for the refresh call.
  Future<bool> refreshToken();

  /// Clears the persisted session (`storageService.clearUserData()`: tokens +
  /// cached screen data, so the next user never sees it) and routes to the
  /// logged-out flow.
  Future<void> clearSession();
}
