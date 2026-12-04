import 'dart:io';

import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Returns [body] from the multipart call and records what was sent.
class _FakeApiService implements ApiService {
  _FakeApiService(this.body);

  final Object? body;
  String? url;
  FormData? data;

  @override
  Future<dynamic> multipartApiService({
    required String method,
    required String url,
    required FormData data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    this.url = url;
    this.data = data;
    return body;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const s3Url = 'https://s3.example.com/bucket/1_IMG_0009.jpeg';
  const success = {
    'statusCode': 200,
    'message': 'Success',
    'data': {'url': s3Url},
  };
  late File file;

  setUp(() async {
    final dir = await Directory.systemTemp.createTemp('upload_test');
    file = File('${dir.path}/IMG_0009.jpeg')..writeAsBytesSync([1, 2, 3]);
  });

  tearDown(() => file.parent.deleteSync(recursive: true));

  test('sends the file as `image` and returns data.url', () async {
    final api = _FakeApiService(success);
    final url = await S3FileUploadService(api).uploadImage(file.path);

    expect(url, s3Url);
    expect(api.url, ApiEndpoints.imageUpload);
    final part = api.data!.files.single;
    expect(part.key, NetworkConstants.imageUploadField);
    expect(part.value.filename, 'IMG_0009.jpeg');
    expect(part.value.contentType.toString(), 'image/jpeg');
  });

  test('decodes a text/plain JSON string body', () async {
    const body =
        '{"statusCode":200,"message":"Success","data":{"url":"$s3Url"}}';
    final url = await S3FileUploadService(_FakeApiService(body))
        .uploadImage(file.path);
    expect(url, s3Url);
  });

  test('throws DataFormatException when the URL is missing', () {
    for (final body in <Object?>[
      null,
      'not json',
      {'data': <String, dynamic>{}},
      {
        'data': {'url': ''},
      },
    ]) {
      expect(
        S3FileUploadService(_FakeApiService(body)).uploadImage(file.path),
        throwsA(isA<DataFormatException>()),
      );
    }
  });
}
