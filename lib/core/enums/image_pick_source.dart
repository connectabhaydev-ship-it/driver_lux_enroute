import '../localization/l10n/app_localizations.dart';

/// Where a picked image comes from.
enum ImagePickSource {
  camera,
  gallery;

  bool get isCamera => this == camera;
}

/// UI text for [ImagePickSource].
extension ImagePickSourceX on ImagePickSource {
  /// "Take Photo" / "Choose from Gallery".
  String label(AppLocalizations l10n) =>
      isCamera ? l10n.kTakePhoto : l10n.kChooseFromGallery;

  /// Settings-dialog text when access to this source was denied.
  String deniedMessage(AppLocalizations l10n) => isCamera
      ? l10n.kCameraPermissionDescription
      : l10n.kPhotosPermissionDescription;
}
