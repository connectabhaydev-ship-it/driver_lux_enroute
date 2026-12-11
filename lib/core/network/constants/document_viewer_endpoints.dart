import 'package:meta/meta.dart';

/// Web viewer for documents the platform WebView can't show itself.
@immutable
abstract final class DocumentViewerEndpoints {
  const DocumentViewerEndpoints._();

  /// Google's viewer showing the **public** PDF at [url]. Google's servers
  /// fetch the file, so never pass a private or signed URL.
  static Uri pdf(Uri url) => Uri.https('docs.google.com', '/gview', {
    'embedded': 'true',
    'url': url.toString(),
  });
}
