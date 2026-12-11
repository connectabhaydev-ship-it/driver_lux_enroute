import '../../core/enums/enums.dart';
import '../../injection_container.dart';
import 'data/data_sources/remote/static_page_remote_data_source.dart';
import 'data/repositories/static_page_repository_impl.dart';
import 'domain/repositories/static_page_repository.dart';
import 'domain/use_cases/static_page_use_case.dart';
import 'presentation/bloc/static_page_cubit.dart';

/// Registers the static pages (Terms, Privacy …).
void injectStaticPages() {
  getIt
    ..registerLazySingleton<StaticPageRemoteDataSource>(
      () => StaticPageRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<StaticPageRepository>(
      () => StaticPageRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => StaticPageUseCase(getIt()))
    // param1: the page to open.
    ..registerFactoryParam<StaticPageCubit, StaticPage, void>(
      (page, _) => StaticPageCubit(page: page, staticPageUseCase: getIt()),
    );
}
