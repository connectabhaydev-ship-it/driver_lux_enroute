import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/logger_service/logger_service.dart';
import '../../domain/use_cases/app_update_use_case.dart';
import 'app_update_state.dart';

/// Launch version check: emits once with the update the server asks for.
/// A failure (offline, server error) is treated as "no update", so the app
/// never blocks on it. Not cached: a stale "force update" would block an app
/// that was already updated.
// cache: off — must reflect the live server answer on every launch
class AppUpdateCubit extends Cubit<AppUpdateState> {
  AppUpdateCubit({required AppUpdateUseCase appUpdateUseCase})
    : _appUpdate = appUpdateUseCase,
      super(const AppUpdateState());

  final AppUpdateUseCase _appUpdate;

  static const _tag = 'AppUpdate';

  Future<void> check() async {
    final result = await _appUpdate.check();
    if (isClosed) return;
    result.fold(
      (e) => AppLogger.warning('Version check failed', tag: _tag, error: e),
      (status) {
        AppLogger.info('Version check: ${status.type.name}', tag: _tag);
        emit(AppUpdateState(type: status.type, message: status.message));
      },
    );
  }
}
