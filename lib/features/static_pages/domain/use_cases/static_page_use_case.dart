import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../entities/static_page_entity.dart';
import '../repositories/static_page_repository.dart';

class StaticPageUseCase {
  StaticPageUseCase(this._repository);

  final StaticPageRepository _repository;

  Future<Either<Exception, StaticPageEntity?>> getPage(StaticPage page) =>
      _repository.getPage(page);
}
