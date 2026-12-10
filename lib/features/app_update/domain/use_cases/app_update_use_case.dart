import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/enums/app_version_platform.dart';
import '../../../../core/services/app_info_service/base_app_info_service.dart';
import '../entities/app_update_status.dart';
import '../entities/app_version_check_params.dart';
import '../repositories/app_update_repository.dart';

class AppUpdateUseCase {
  AppUpdateUseCase(this._repository, this._appInfo);

  final AppUpdateRepository _repository;
  final BaseAppInfoService _appInfo;

  /// Asks the server whether this build (version, platform, app) must or can
  /// be updated.
  Future<Either<Exception, AppUpdateStatus>> check() =>
      _repository.checkVersion(
        AppVersionCheckParams(
          version: _appInfo.version,
          platform: AppVersionPlatform.of(
            role: AppConstants.appRole,
            isIos: defaultTargetPlatform == TargetPlatform.iOS,
          ),
        ),
      );
}
