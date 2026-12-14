import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeResponse = ({int status, Object? body});

/// [HttpClientAdapter] that answers every request from [handler].
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler, {this.responseHeaders = const {}});

  /// Fixed status and body for every request.
  factory FakeHttpAdapter.fixed(
    int status,
    Object? body, {
    Map<String, List<String>> responseHeaders = const {},
  }) => FakeHttpAdapter(
    (_) => (status: status, body: body),
    responseHeaders: responseHeaders,
  );

  /// Extra headers added to every response.
  final Map<String, List<String>> responseHeaders;

  final FakeResponse Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  /// Headers as they were when each request was sent (a retry reuses and
  /// mutates the same [RequestOptions]).
  final List<Map<String, dynamic>> sentHeaders = [];

  /// Requests that never answer, until they are cancelled.
  bool Function(RequestOptions options)? delayFor;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    sentHeaders.add(Map.of(options.headers));
    if (delayFor?.call(options) ?? false) await cancelFuture;
    final response = handler(options);
    return ResponseBody.fromString(
      jsonEncode(response.body),
      response.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        ...responseHeaders,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
