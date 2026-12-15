import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../config/env/environment_config.dart';
import '../../localization/app_l10n.dart';
import '../api_response/api_raw_response.dart';
import '../app_exception/app_exceptions.dart';
import '../constants/api_endpoints.dart';
import '../constants/network_constants.dart';
import '../utils/api_error_parser.dart';
import 'api_service.dart';

/// Dio implementation of [ApiService]: base options, HTTP calls and mapping
/// every failure to an [AppExceptions] subclass.
///
/// Cross-cutting behaviour lives in separate interceptors
/// (`core/network/interceptors/`), passed in [interceptors] and run in list
/// order. The chain is composed in `injection_container.dart`.
class DioApiService implements ApiService {
  DioApiService({Dio? dio, Iterable<Interceptor> interceptors = const []})
    : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = EnvironmentConfig.instance.apiBaseUrl
      ..connectTimeout = NetworkConstants.connectTimeout
      ..receiveTimeout = NetworkConstants.receiveTimeout
      ..sendTimeout = NetworkConstants.sendTimeout
      ..responseType = NetworkConstants.responseTypeJson
      ..headers[Headers.contentTypeHeader] = NetworkConstants.contentTypeJson
      ..headers[Headers.acceptHeader] = NetworkConstants.acceptJson;
    _dio.interceptors.addAll(interceptors);
  }

  final Dio _dio;

  // ───────────────────────────── HTTP methods ─────────────────────────────

  @override
  Future<dynamic> getApiService({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.get<dynamic>(
      url,
      queryParameters: queryParams,
      options: Options(headers: headers),
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<dynamic> postApiService({
    required String url,
    Map<String, dynamic>? headers,
    Object? body,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.post<dynamic>(
      url,
      data: body,
      options: Options(headers: headers),
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<ApiRawResponse> postWithHeadersApiService({
    required String url,
    Map<String, dynamic>? headers,
    Object? body,
    CancelToken? cancelToken,
  }) async {
    final response = await _fetch(
      () => _dio.post<dynamic>(
        url,
        data: body,
        options: Options(headers: headers),
        cancelToken: cancelToken,
      ),
    );
    return ApiRawResponse(data: response.data, headers: response.headers.map);
  }

  @override
  Future<dynamic> putApiService({
    required String url,
    required Object? body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.put<dynamic>(
      url,
      data: body,
      options: Options(headers: headers),
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<dynamic> patchApiService({
    required String url,
    required Object? body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.patch<dynamic>(
      url,
      data: body,
      options: Options(headers: headers),
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<dynamic> deleteApiService({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    Object? body,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.delete<dynamic>(
      url,
      data: body,
      queryParameters: queryParams,
      options: Options(headers: headers),
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<dynamic> multipartApiService({
    required String method,
    required String url,
    required FormData data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.request<dynamic>(
      url,
      data: data,
      queryParameters: queryParams,
      options: Options(method: method, headers: headers),
      onSendProgress: onSendProgress,
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<Uint8List> downloadFileService({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        url,
        queryParameters: queryParams,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
        options: Options(headers: headers, responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const <int>[]);
    } catch (e) {
      throw _mapError(e);
    }
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async =>
      (await _fetch(request)).data;

  /// Runs [request] and maps any failure to an [AppExceptions].
  Future<Response<dynamic>> _fetch(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } catch (e) {
      throw _mapError(e);
    }
  }

  // ───────────────────────────── Error mapping ─────────────────────────────

  AppExceptions _mapError(Object error) {
    if (error is AppExceptions) return error;

    final l10n = appL10n;

    if (error is DioException) {
      final response = error.response;
      if (response != null) {
        final statusCode = response.statusCode ?? 0;
        final message =
            ApiErrorParser.message(response) ?? l10n.kSomethingWentWrong;
        switch (statusCode) {
          case HttpStatus.badRequest:
            return BadRequestException(message);
          case HttpStatus.unauthorized:
            // A protected endpoint's 401 text is technical ("No authorization
            // token provided"): show the readable session-expired message.
            return UnAuthorizedException(
              ApiEndpoints.public.contains(error.requestOptions.path)
                  ? message
                  : l10n.kSessionExpired,
            );
          case HttpStatus.forbidden:
            return ForbiddenException(message);
          case HttpStatus.notFound:
            return NotFoundException(message);
          case HttpStatus.conflict:
            return ConflictException(message, ApiErrorParser.code(response));
          case HttpStatus.requestEntityTooLarge:
            return RequestEntityTooLargeException(message);
          case HttpStatus.unprocessableEntity:
            return ValidationException(message);
          case HttpStatus.tooManyRequests:
            return TooManyRequestsException(message);
        }
        if (statusCode >= HttpStatus.internalServerError) {
          return InternalServerErrorException(l10n.kErrorServer(statusCode));
        }
      }

      return switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.transformTimeout => FetchDataException(
          l10n.kErrorTimeout,
        ),
        DioExceptionType.cancel => const RequestCancelledException(),
        DioExceptionType.badCertificate => FetchDataException(
          l10n.kErrorBadCertificate,
        ),
        DioExceptionType.connectionError => NoConnectionException(
          error.message ?? l10n.kErrorNoInternet,
        ),
        DioExceptionType.badResponse => FetchDataException(
          l10n.kErrorBadResponse(response?.statusCode ?? 0),
        ),
        DioExceptionType.unknown =>
          error.error is SocketException
              ? FetchDataException(l10n.kErrorNoInternet)
              : FetchDataException(l10n.kSomethingWentWrong),
      };
    }

    if (error is SocketException) {
      return FetchDataException(l10n.kErrorNoInternet);
    }
    if (error is FormatException) {
      return DataFormatException(l10n.kErrorDataFormat);
    }
    return AppExceptions(l10n.kSomethingWentWrong);
  }
}
