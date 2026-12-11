import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// Where a static page lives: an item of `GET /api/webview`.
@immutable
class StaticPageEntity extends Equatable {
  const StaticPageEntity({
    required this.url,
    this.id,
    this.page,
    this.docType = StaticPageDocType.url,
  });

  /// `webviewId`.
  final String? id;

  /// `status`; null for a page this app doesn't know.
  final StaticPage? page;

  /// Absolute URL of the page.
  final String url;
  final StaticPageDocType docType;

  @override
  List<Object?> get props => [id, page, url, docType];
}
