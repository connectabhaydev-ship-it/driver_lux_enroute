import 'package:dartz/dartz.dart';

/// Runs a repository call and folds a thrown [Exception] into a [Left], so
/// blocs get an `Either` instead of a throw.
Future<Either<Exception, T>> guardCall<T>(Future<T> Function() call) async {
  try {
    return Right(await call());
  } on Exception catch (e) {
    return Left(e);
  }
}
