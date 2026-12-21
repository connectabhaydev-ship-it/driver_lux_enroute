import 'package:dartz/dartz.dart';

import '../../localization/app_l10n.dart';
import '../../services/logger_service/app_logger.dart';
import '../app_exception/app_exceptions.dart';

/// Runs a repository call and folds anything it throws into a [Left], so
/// blocs get an `Either` instead of a throw.
///
/// Non-[Exception] throws (a `TypeError` while parsing an unexpected
/// response …) become a [DataFormatException]. Letting them escape would
/// leave the caller's state stuck on loading.
Future<Either<Exception, T>> guardCall<T>(Future<T> Function() call) async {
  try {
    return Right(await call());
  } on Exception catch (e) {
    return Left(e);
  } on Object catch (e, s) {
    AppLogger.error(
      'Repository call failed',
      tag: 'Api',
      error: e,
      stackTrace: s,
    );
    return Left(DataFormatException(appL10n.kErrorDataFormat));
  }
}
