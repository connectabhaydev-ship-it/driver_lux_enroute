import 'package:dio/dio.dart';

import '../../services/logger_service/app_logger.dart';

/// Logs every request, response and error through [AppLogger].
///
/// Sensitive headers and body fields are masked. Put it **last** in the
/// chain so the request log shows the final headers.
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor({this.maxBodyLength = 2000});

  /// Longer bodies are truncated in the log.
  final int maxBodyLength;

  static const String _tag = 'HTTP';
  static const String _mask = '***';
  static const Set<String> _sensitiveHeaders = {
    'authorization',
    'cookie',
    'set-cookie',
    'x-goog-api-key',
  };

  /// Query parameters masked in logged URLs (Google `key`).
  static const Set<String> _sensitiveQuery = {'key'};
  static const Set<String> _sensitiveFields = {
    'password',
    'confirmpassword',
    'oldpassword',
    'newpassword',
    'token',
    'accesstoken',
    'refreshtoken',
    'otp',
    'pin',
    'cvv',
    'cardnumber',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.debug(
      '➡️ ${options.method} ${_maskUri(options.uri)}\n'
      'Headers: ${_maskHeaders(options.headers)}\n'
      'Body: ${_formatBody(options.data)}',
      tag: _tag,
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.debug(
      '✅ ${response.statusCode} ${response.requestOptions.method} ${_maskUri(response.realUri)}\n'
      '${_formatBody(response.data)}',
      tag: _tag,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    AppLogger.warning(
      '❌ ${err.type.name} ${err.requestOptions.method} ${_maskUri(err.requestOptions.uri)}\n'
      '${response == null ? 'No response: ${err.message}' : 'Status: ${response.statusCode}\n${_formatBody(response.data)}'}',
      tag: _tag,
    );
    handler.next(err);
  }

  Uri _maskUri(Uri uri) =>
      uri.queryParameters.keys.any(_sensitiveQuery.contains)
      ? uri.replace(
          queryParameters: {
            for (final MapEntry(:key, :value) in uri.queryParameters.entries)
              key: _sensitiveQuery.contains(key) ? _mask : value,
          },
        )
      : uri;

  Map<String, dynamic> _maskHeaders(Map<String, dynamic> headers) => {
    for (final MapEntry(:key, :value) in headers.entries)
      key: _sensitiveHeaders.contains(key.toLowerCase()) ? _mask : value,
  };

  String _formatBody(Object? data) {
    final text = switch (data) {
      null => '-',
      FormData() =>
        'FormData(fields: ${_maskValue(Map.fromEntries(data.fields))}, '
            'files: ${data.files.map((f) => f.value.filename ?? f.key).toList()})',
      List<int>() => '<${data.length} bytes>',
      _ => _maskValue(data).toString(),
    };
    return text.length > maxBodyLength
        ? '${text.substring(0, maxBodyLength)}… (truncated)'
        : text;
  }

  Object? _maskValue(Object? value) => switch (value) {
    Map() => {
      for (final MapEntry(:key, value: v) in value.entries)
        key: _sensitiveFields.contains(key.toString().toLowerCase())
            ? _mask
            : _maskValue(v),
    },
    List() => value.map(_maskValue).toList(),
    _ => value,
  };
}
