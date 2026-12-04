import 'package:driver_lux_enroute/core/services/services.dart';

/// Records the last badge count instead of touching the launcher.
class FakeAppBadgeService implements BaseAppBadgeService {
  int? count;

  @override
  Future<void> sync(int unreadCount) async =>
      count = unreadCount > 0 ? unreadCount : 0;

  @override
  Future<void> clear() => sync(0);
}
