import 'package:meta/meta.dart';

import '../../../domain/entities/app_version_check_params.dart';

/// Query of `GET /api/version/check`.
@immutable
class AppVersionCheckRequestModel {
  const AppVersionCheckRequestModel(this.params);

  final AppVersionCheckParams params;

  Map<String, dynamic> toQuery() => {
    'v': params.version,
    'appType': params.platform.apiKey,
  };
}
