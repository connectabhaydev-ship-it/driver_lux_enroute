import 'package:dartz/dartz.dart';

import '../entities/app_update_status.dart';
import '../entities/app_version_check_params.dart';

abstract class AppUpdateRepository {
  Future<Either<Exception, AppUpdateStatus>> checkVersion(
    AppVersionCheckParams params,
  );
}
