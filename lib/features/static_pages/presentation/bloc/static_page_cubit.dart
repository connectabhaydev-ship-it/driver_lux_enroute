import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/utils/json_utils.dart';
import '../../data/models/static_page_model.dart';
import '../../domain/use_cases/static_page_use_case.dart';
import 'static_page_state.dart';

/// Where [page] lives, cached per page. The cached URL opens at once; it is
/// still checked on every open, because the backend replaces the file (new
/// URL) when the terms change.
class StaticPageCubit extends HydratedCubit<StaticPageState> {
  StaticPageCubit({
    required this.page,
    required StaticPageUseCase staticPageUseCase,
  }) : _staticPage = staticPageUseCase,
       super(const StaticPageState());

  final StaticPage page;
  final StaticPageUseCase _staticPage;

  static const _tag = 'StaticPage';

  @override
  String get id => page.name;

  /// A failure keeps the cached page.
  Future<void> load() async {
    emit(StaticPageState(page: state.page, apiStatus: ApiStatus.loading));
    final result = await _staticPage.getPage(page);
    if (isClosed) return;
    result.fold(
      (e) {
        AppLogger.warning('Page URL failed', tag: _tag, error: e);
        emit(StaticPageState(page: state.page, apiStatus: ApiStatus.error));
      },
      (found) {
        if (found == null) {
          AppLogger.warning('No URL set for ${page.apiValue}', tag: _tag);
        }
        emit(
          StaticPageState(
            page: found ?? state.page,
            apiStatus: found == null ? ApiStatus.error : ApiStatus.success,
          ),
        );
      },
    );
  }

  /// Restores the page only (no status).
  @override
  StaticPageState? fromJson(Map<String, dynamic> json) {
    try {
      final cached = JsonUtils.toMap(json['page']);
      return cached == null
          ? null
          : StaticPageState(page: StaticPageModel.fromJson(cached));
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(StaticPageState state) {
    final page = state.page;
    return page == null
        ? null
        : {'page': StaticPageModel.fromEntity(page).toJson()};
  }
}
