import 'package:meta/meta.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/logger_service/app_logger.dart';

/// Opens links outside the app (Terms, Privacy, support pages …) in the
/// browser or the app that owns the link. Every external link goes through
/// here — never call `url_launcher` directly.
///
/// Calls `launchUrl` directly (no `canLaunchUrl`), so no Android `<queries>`
/// or iOS `LSApplicationQueriesSchemes` setup is needed.
@immutable
abstract final class UrlLauncherUtils {
  const UrlLauncherUtils._();

  static const String _tag = 'Links';

  /// True when the link opened; false for an invalid URL or no handler.
  static Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      AppLogger.warning('Not a valid link: $url', tag: _tag);
      return false;
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object catch (e, s) {
      AppLogger.warning(
        'Could not open $url',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }
}
