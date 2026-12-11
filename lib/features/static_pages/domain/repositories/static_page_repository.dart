import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../entities/static_page_entity.dart';

abstract class StaticPageRepository {
  /// Null when the backend has no such page.
  Future<Either<Exception, StaticPageEntity?>> getPage(StaticPage page);
}
