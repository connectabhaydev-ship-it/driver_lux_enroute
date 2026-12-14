import 'package:dio/dio.dart';

import '../../services/auth_service/base_auth_service.dart';
import '../../services/logger_service/app_logger.dart';
import '../constants/network_constants.dart';
import '../utils/api_error_parser.dart';

/// Handles `401` on authenticated requests:
///
/// 1. If the token changed since the request was sent (another request
///    already refreshed it), retry with the new token.
/// 2. Otherwise refresh once via [BaseAuthService.refreshToken] — parallel
///    401s share the same refresh — and retry on success.
/// 3. If refresh fails or the retry is 401 again, expire the session once:
///    [onSessionEnding] (stop realtime first), then
///    [BaseAuthService.clearSession], then [onSessionExpired] (cancel
///    in-flight requests, tell the user why).
///
/// The failed request is rethrown as a cancel, not a 401: the user is told
/// once by [onSessionExpired], so screens stay silent instead of toasting.
///
/// Must come **after** [AuthTokenInterceptor] in the chain.
class UnauthorizedInterceptor extends Interceptor {
  UnauthorizedInterceptor({
    required this._dio,
    required this._authService,
    this._onSessionEnding,
    this._onSessionExpired,
  });

  static const String _tag = 'Auth';
  static const String _retriedKey = 'unauthorized_interceptor_retried';

  final Dio _dio;
  final BaseAuthService? Function() _authService;
  final Future<void> Function()? _onSessionEnding;
  final void Function(String? serverMessage)? _onSessionExpired;

  Future<bool>? _refreshInFlight;
  bool _sessionExpired = false;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // A request carrying a token again means the user signed back in.
    if (options.headers.containsKey(NetworkConstants.authorizationHeader)) {
      _sessionExpired = false;
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final auth = _authService();
    final options = err.requestOptions;
    final sentAuthHeader =
        options.headers[NetworkConstants.authorizationHeader];

    if (err.response?.statusCode != 401 ||
        auth == null ||
        sentAuthHeader == null) {
      return handler.next(err);
    }

    if (options.extra[_retriedKey] != true) {
      final currentToken = auth.token;
      final tokenAlreadyRefreshed =
          currentToken != null &&
          currentToken.isNotEmpty &&
          sentAuthHeader != currentToken;

      if (tokenAlreadyRefreshed || await _refreshOnce(auth)) {
        options.extra[_retriedKey] = true;
        try {
          return handler.resolve(await _dio.fetch<dynamic>(options));
        } on DioException catch (retryError) {
          return handler.next(retryError);
        }
      }
    }

    await _expireSessionOnce(auth, err.response);
    handler.next(
      DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
        error: err.error,
      ),
    );
  }

  Future<bool> _refreshOnce(BaseAuthService auth) {
    return _refreshInFlight ??= () async {
      try {
        AppLogger.info('Access token rejected, refreshing', tag: _tag);
        final refreshed = await auth.refreshToken();
        AppLogger.info(
          refreshed ? 'Token refreshed' : 'Token refresh unavailable',
          tag: _tag,
        );
        return refreshed;
      } on Object catch (e, s) {
        AppLogger.warning(
          'Token refresh failed',
          tag: _tag,
          error: e,
          stackTrace: s,
        );
        return false;
      } finally {
        _refreshInFlight = null;
      }
    }();
  }

  Future<void> _expireSessionOnce(
    BaseAuthService auth,
    Response<dynamic>? response,
  ) async {
    if (_sessionExpired) return;
    _sessionExpired = true;
    AppLogger.warning('Session expired, signing out', tag: _tag);
    try {
      await _onSessionEnding?.call();
    } on Object catch (e, s) {
      AppLogger.warning(
        'Stopping session services failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
    }
    await auth.clearSession();
    _onSessionExpired?.call(ApiErrorParser.message(response));
  }
}
