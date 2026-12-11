import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../domain/entities/static_page_entity.dart';
import '../../domain/repositories/static_page_repository.dart';
import '../data_sources/remote/static_page_remote_data_source.dart';

class StaticPageRepositoryImpl implements StaticPageRepository {
  StaticPageRepositoryImpl(this._remote);

  final StaticPageRemoteDataSource _remote;

  @override
  Future<Either<Exception, StaticPageEntity?>> getPage(StaticPage page) =>
      guardCall(() => _remote.getPage(page));
}
