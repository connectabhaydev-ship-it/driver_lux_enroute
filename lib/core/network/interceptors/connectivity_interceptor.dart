import 'package:dio/dio.dart';

import '../../localization/app_l10n.dart';

/// Rejects requests immediately while the device is offline, instead of
/// waiting for a connect timeout.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor({required this._isConnected});

  final bool Function() _isConnected;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_isConnected()) return handler.next(options);

    final message = appL10n.kYouAreOffline;
    handler.reject(
      DioException(
        requestOptions: options,
        error: message,
        message: message,
        type: DioExceptionType.connectionError,
      ),
      true,
    );
  }
}
