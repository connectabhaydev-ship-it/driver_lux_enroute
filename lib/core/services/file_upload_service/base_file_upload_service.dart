import 'package:dio/dio.dart';

/// Uploads a local file and returns its public URL. Shared by every feature
/// that sends a file (profile photo, documents …); never call the upload
/// endpoint from a feature data source.
abstract class BaseFileUploadService {
  /// Uploads the image at [filePath] and returns its URL.
  Future<String> uploadImage(
    String filePath, {
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  });
}
