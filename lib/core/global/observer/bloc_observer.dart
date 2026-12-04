import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/logger_service/app_logger.dart';

/// Logs bloc state changes (debug) and errors through [AppLogger].
class AppBlocObserver extends BlocObserver {
  static const String _tag = 'Bloc';

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    AppLogger.debug('${bloc.runtimeType} $change', tag: _tag);
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.error(
      '${bloc.runtimeType} failed',
      tag: _tag,
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }
}
