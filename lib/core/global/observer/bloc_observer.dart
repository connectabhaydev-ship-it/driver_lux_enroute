import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/logger_service/app_logger.dart';

/// Logs bloc state changes (debug, types only) and errors through [AppLogger].
class AppBlocObserver extends BlocObserver {
  static const String _tag = 'Bloc';

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    // Types only: a full state dump holds user data (names, notes, chat) and
    // free text with line breaks that splits the log entry.
    AppLogger.debug(
      '${bloc.runtimeType}: ${change.currentState.runtimeType} → '
      '${change.nextState.runtimeType}',
      tag: _tag,
    );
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
