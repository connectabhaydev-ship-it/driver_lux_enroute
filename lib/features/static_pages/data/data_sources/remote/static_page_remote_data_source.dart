import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../../../core/utils/json_utils.dart';
import '../../models/static_page_model.dart';

/// Static pages API (public, no token).
abstract class StaticPageRemoteDataSource {
  Future<StaticPageModel?> getPage(StaticPage page);
}

class StaticPageRemoteDataSourceImpl implements StaticPageRemoteDataSource {
  StaticPageRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/webview?status=` → `data[]`, empty when the page isn't set.
  @override
  Future<StaticPageModel?> getPage(StaticPage page) async {
    final json = await _api.getApiService(
      url: ApiEndpoints.staticPages,
      queryParams: {'status': page.apiValue},
    );
    final data = json is Map<String, dynamic> ? json['data'] : null;
    for (final item in JsonUtils.toMapList(data)) {
      final model = StaticPageModel.fromJson(item);
      if (model?.page == page) return model;
    }
    return null;
  }
}
