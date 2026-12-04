import 'package:meta/meta.dart';

/// A local image chosen (and cropped) by the user, ready to upload.
@immutable
class PickedImage {
  const PickedImage({required this.path, required this.name});

  /// Absolute path of the final (cropped, compressed) file.
  final String path;

  /// Original file name, e.g. for the upload's multipart name.
  final String name;
}
