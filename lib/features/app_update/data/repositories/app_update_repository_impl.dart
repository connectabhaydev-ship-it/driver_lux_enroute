import 'package:dartz/dartz.dart';

import '../../../../core/network/network.dart';
import '../../domain/entities/app_update_status.dart';
import '../../domain/entities/app_version_check_params.dart';
import '../../domain/repositories/app_update_repository.dart';
import '../data_sources/remote/app_update_remote_data_source.dart';

class AppUpdateRepositoryImpl implements AppUpdateRepository {
  AppUpdateRepositoryImpl(this._remote);

  final AppUpdateRemoteDataSource _remote;

  @override
  Future<Either<Exception, AppUpdateStatus>> checkVersion(
    AppVersionCheckParams params,
  ) => guardCall(() => _remote.checkVersion(params));
}
