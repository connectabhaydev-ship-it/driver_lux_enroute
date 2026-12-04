import 'package:meta/meta.dart';

/// Request lifecycle status, kept in every bloc state as `apiStatus`.
enum ApiStatus { initial, loading, success, error }

extension ApiStatusX on ApiStatus {
  bool get isInitial => this == ApiStatus.initial;
  bool get isLoading => this == ApiStatus.loading;
  bool get isSuccess => this == ApiStatus.success;
  bool get isError => this == ApiStatus.error;
}

/// Wraps a value with its [ApiStatus] and an optional error message.
@immutable
class ApiResponse<T> {
  const ApiResponse({
    this.message,
    this.data,
    this.apiStatus = ApiStatus.initial,
  });

  const ApiResponse.initial({this.data})
    : message = null,
      apiStatus = ApiStatus.initial;

  const ApiResponse.loading()
    : message = null,
      data = null,
      apiStatus = ApiStatus.loading;

  const ApiResponse.success({required this.data})
    : message = null,
      apiStatus = ApiStatus.success;

  const ApiResponse.error({required this.message})
    : data = null,
      apiStatus = ApiStatus.error;

  final String? message;
  final T? data;
  final ApiStatus apiStatus;

  @override
  String toString() =>
      'ApiResponse{message: $message, data: $data, apiStatus: $apiStatus}';
}
