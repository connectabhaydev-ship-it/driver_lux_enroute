import 'dart:convert';

import 'package:dio/dio.dart';

import '../../localization/app_l10n.dart';
import '../../network/network.dart';
import 'base_file_upload_service.dart';

/// [BaseFileUploadService] backed by `POST /api/s3upload/image-upload` (the
/// fast variant: the server returns the URL before the S3 upload finishes, so
/// the URL can 404 for a moment).
class S3FileUploadService implements BaseFileUploadService {
  S3FileUploadService(this._api);

  final ApiService _api;

  @override
  Future<String> uploadImage(
    String filePath, {
    bool waitForStorage = false,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    // Filename and content type are derived from the path by Dio.
    final data = FormData.fromMap({
      NetworkConstants.imageUploadField: await MultipartFile.fromFile(filePath),
    });
    final body = await _api.multipartApiService(
      method: NetworkConstants.methodPost,
      url: waitForStorage
          ? ApiEndpoints.imageUploadSync
          : ApiEndpoints.imageUpload,
      data: data,
      onSendProgress: onSendProgress,
      cancelToken: cancelToken,
    );
    final url = _readUrl(body);
    if (url == null) throw DataFormatException(appL10n.kSomethingWentWrong);
    return url;
  }

  /// `{ data: { url } }`. The server replies with `Content-Type: text/plain`,
  /// so the body may arrive as a JSON string.
  String? _readUrl(Object? body) {
    Object? json = body;
    if (json is String) {
      try {
        json = jsonDecode(json);
      } on FormatException {
        return null;
      }
    }
    final data = json is Map<String, dynamic> ? json['data'] : null;
    final url = data is Map<String, dynamic> ? data['url'] : null;
    return url is String && url.isNotEmpty ? url : null;
  }
}
