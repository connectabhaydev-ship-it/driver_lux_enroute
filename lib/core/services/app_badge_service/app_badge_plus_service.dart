import 'package:app_badge_plus/app_badge_plus.dart';

import '../logger_service/logger_service.dart';
import 'base_app_badge_service.dart';

/// [BaseAppBadgeService] backed by `app_badge_plus`.
///
/// iOS always shows the number. On Android it depends on the launcher
/// (Samsung, Huawei, Oppo, Vivo, Sony …); Pixel / stock launchers ignore it
/// and the call does nothing there. It posts or cancels no notifications.
class AppBadgePlusService implements BaseAppBadgeService {
  static const String _tag = 'Badge';

  @override
  Future<void> sync(int unreadCount) async {
    final count = unreadCount > 0 ? unreadCount : 0;
    try {
      await AppBadgePlus.updateBadge(count);
    } on Object catch (error, stackTrace) {
      // Permission denied or launcher unsupported: nothing else to do.
      AppLogger.warning(
        '❌ Badge update to $count failed',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> clear() => sync(0);
}
