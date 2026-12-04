import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../api_response/api_raw_response.dart';

/// Transport contract for remote data sources. Data sources call only these
/// methods; the implementation ([DioApiService]) owns base URL, auth headers,
/// logging and mapping errors to `AppExceptions`.
abstract class ApiService {
  Future<dynamic> getApiService({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    CancelToken? cancelToken,
  });

  Future<dynamic> postApiService({
    required String url,
    Map<String, dynamic>? headers,
    Object? body,
    CancelToken? cancelToken,
  });

  /// Like [postApiService], but also returns the response headers.
  Future<ApiRawResponse> postWithHeadersApiService({
    required String url,
    Map<String, dynamic>? headers,
    Object? body,
    CancelToken? cancelToken,
  });

  Future<dynamic> putApiService({
    required String url,
    required Object? body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  });

  Future<dynamic> patchApiService({
    required String url,
    required Object? body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  });

  Future<dynamic> deleteApiService({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    Object? body,
    CancelToken? cancelToken,
  });

  /// [method] is the HTTP verb, e.g. `POST` or `PUT`.
  Future<dynamic> multipartApiService({
    required String method,
    required String url,
    required FormData data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  });

  /// Downloads raw bytes (PDF, Excel, ZIP …).
  Future<Uint8List> downloadFileService({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  });
}
