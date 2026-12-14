import 'package:dio/dio.dart';

import '../constants/network_constants.dart';

/// Adds `Authorization: <token>` (raw JWT) when a token is available.
/// The token is read on every request, so a refreshed token is picked up
/// automatically (including by retried requests).
///
/// Authenticated requests without their own [CancelToken] share one session
/// token, so [cancelInFlight] stops them all when the session ends.
class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor({required this._token});

  final String? Function() _token;
  CancelToken _session = CancelToken();

  /// Cancels every authenticated request still in flight. Later requests
  /// get a fresh token.
  void cancelInFlight() {
    final ended = _session;
    _session = CancelToken();
    ended.cancel('Session ended');
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _token();
    if (token != null && token.isNotEmpty) {
      options.headers[NetworkConstants.authorizationHeader] = token;
      options.cancelToken ??= _session;
    }
    handler.next(options);
  }
}
