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

  /// Driving directions from the device's location (Maps app if installed,
  /// else the browser).
  static const String _mapsDirections =
      'https://www.google.com/maps/dir/?api=1&travelmode=driving&destination=';

  /// Google Maps opened on the device's area, with no destination.
  static const String _mapsHome =
      'https://www.google.com/maps/@?api=1&map_action=map';

  /// Opens Google Maps with no route (e.g. an hourly ride, which has no
  /// drop-off).
  static Future<bool> openMaps() => open(_mapsHome);

  /// Opens Google Maps with driving directions to [latitude], [longitude].
  static Future<bool> openDirections(double latitude, double longitude) =>
      open('$_mapsDirections$latitude,$longitude');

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
