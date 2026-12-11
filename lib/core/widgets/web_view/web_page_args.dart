import 'package:meta/meta.dart';

/// What `AppWebViewScreen` shows: an app bar [title] and the page [url].
@immutable
final class WebPageArgs {
  const WebPageArgs({
    required this.title,
    required this.url,
    this.isPdf = false,
  });

  final String title;
  final String url;

  /// [url] is a public PDF. Android's WebView can't show one (nor can iOS in
  /// Lockdown Mode), so it opens there in `DocumentViewerEndpoints.pdf`.
  final bool isPdf;
}
