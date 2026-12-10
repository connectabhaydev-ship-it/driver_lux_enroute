import 'package:meta/meta.dart';

import '../../../../core/enums/app_version_platform.dart';

/// Query of `GET /api/version/check`.
@immutable
class AppVersionCheckParams {
  const AppVersionCheckParams({required this.version, required this.platform});

  /// Installed version, e.g. `1.0.0` (`v`).
  final String version;

  /// Store listing (`appType`).
  final AppVersionPlatform platform;
}
