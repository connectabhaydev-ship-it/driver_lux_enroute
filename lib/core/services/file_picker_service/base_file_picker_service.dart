import '../../enums/enums.dart';
import 'image_crop_options.dart';
import 'picked_image.dart';

/// Picks an image from the camera or gallery and crops it. Shared by every
/// feature that needs a photo (profile picture, documents …).
abstract interface class BaseFilePickerService {
  /// Picks an image, then opens the crop screen.
  ///
  /// With no [source], first asks the user (camera or gallery dialog).
  /// Returns null when the user cancels at any step, denies access (an
  /// "Open Settings" dialog is shown) or a pick is already in progress.
  Future<PickedImage?> pickImage({
    ImagePickSource? source,
    ImageCropOptions crop = const ImageCropOptions(),
  });
}
