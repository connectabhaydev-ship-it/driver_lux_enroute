import 'package:meta/meta.dart';

import '../../../config/env/environment_config.dart';
import '../../enums/enums.dart';
import '../../localization/l10n/app_localizations.dart';
import '../../network/constants/api_endpoints.dart';

/// What `AppWebViewScreen` shows: an app bar [title] and the page [url].
@immutable
final class WebPageArgs {
  const WebPageArgs({required this.title, required this.url});

  /// A backend static page (Terms, Privacy …). The endpoint redirects to the
  /// page itself, so the WebView loads it directly.
  factory WebPageArgs.staticPage(StaticPage page, AppLocalizations l10n) =>
      WebPageArgs(
        title: page.title(l10n),
        url: EnvironmentConfig.instance.apiUrl(
          ApiEndpoints.staticPage(page.apiValue),
        ),
      );

  final String title;
  final String url;
}
