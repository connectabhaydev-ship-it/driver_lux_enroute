import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/static_page_entity.dart';

/// `{ webviewId, status, url, docType }` of `GET /api/webview`.
@immutable
class StaticPageModel extends StaticPageEntity {
  const StaticPageModel({
    required super.url,
    super.id,
    super.page,
    super.docType,
  });

  factory StaticPageModel.fromEntity(StaticPageEntity entity) =>
      StaticPageModel(
        id: entity.id,
        page: entity.page,
        url: entity.url,
        docType: entity.docType,
      );

  /// Null without a URL: there is nothing to open.
  static StaticPageModel? fromJson(Map<String, dynamic> json) {
    final url = JsonUtils.toText(json['url'])?.trim();
    if (url == null) return null;
    return StaticPageModel(
      id: JsonUtils.toText(json['webviewId']),
      page: StaticPage.fromApi(JsonUtils.toText(json['status'])),
      // Some URLs are saved without a scheme ("s3.amazonaws.com/…").
      url: url.contains('://') ? url : 'https://$url',
      docType: StaticPageDocType.fromApi(JsonUtils.toText(json['docType'])),
    );
  }

  Map<String, dynamic> toJson() => {
    'webviewId': id,
    'status': page?.apiValue,
    'url': url,
    'docType': docType.apiValue,
  };
}
