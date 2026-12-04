import 'package:meta/meta.dart';

/// A response body together with its headers, for the few calls that read a
/// header (the login token comes back in `Authorization`).
@immutable
class ApiRawResponse {
  const ApiRawResponse({required this.data, this.headers = const {}});

  final Object? data;

  /// Header names are lower-case.
  final Map<String, List<String>> headers;

  /// First value of [name] (case-insensitive), or null.
  String? header(String name) {
    final values = headers[name.toLowerCase()];
    return values == null || values.isEmpty ? null : values.first;
  }
}
