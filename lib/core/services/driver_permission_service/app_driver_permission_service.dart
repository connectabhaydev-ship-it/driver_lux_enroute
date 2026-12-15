import '../../../generated/assets.gen.dart';
import '../../enums/enums.dart';
import '../../localization/app_l10n.dart';
import '../../widgets/dialogs/app_dialog.dart';
import '../../widgets/universal_image.dart';
import '../dialog_service/dialog_service.dart';
import '../location_service/base_location_service.dart';
import '../logger_service/logger_service.dart';
import '../notification_service/service/base_notification_service.dart';
import '../permission_service.dart';
import 'base_driver_permission_service.dart';

/// [BaseDriverPermissionService] over the location and notification services.
class AppDriverPermissionService implements BaseDriverPermissionService {
  AppDriverPermissionService(
    this._location,
    this._notifications,
    this._permissions,
    this._dialogs,
  );

  final BaseLocationService _location;
  final BaseNotificationService _notifications;
  final PermissionService _permissions;
  final BaseDialogService _dialogs;

  static const String _tag = 'Permissions';

  Future<void>? _requesting;
  Future<bool>? _ensuring;

  /// Prompted for a ride this session and still off. The system may not
  /// prompt again (Android doesn't say), so these go to the settings.
  final Set<DriverPermission> _prompted = {};

  @override
  Future<void> get settled => _requesting ?? Future<void>.value();

  @override
  Future<void> requestAll() => _requesting ??= _requestAll()
      .onError<Object>(
        (e, s) => AppLogger.warning(
          'Permission requests failed',
          tag: _tag,
          error: e,
          stackTrace: s,
        ),
      )
      .whenComplete(() => _requesting = null);

  /// The only place that asks without a ride step. Location, precise
  /// location (live tracking), then notifications, explained here only while
  /// their prompt can show.
  Future<void> _requestAll() async {
    if (await _location.requestPermission()) {
      await _location.requestPreciseAccuracy();
    }
    if (await _notifications.access() == PermissionAccess.askable) {
      final l10n = appL10n;
      await _permissions.explain(
        icon: UniversalImage(path: Assets.svgs.bell.path),
        title: DriverPermission.notifications.title(l10n),
        message: DriverPermission.notifications.message(l10n),
      );
    }
    await _notifications.requestPermission();
  }

  @override
  Future<bool> ensureForRide() =>
      _ensuring ??= _ensureForRide().whenComplete(() => _ensuring = null);

  Future<bool> _ensureForRide() async {
    while (true) {
      final missing = await _missing();
      if (missing.isEmpty) return true;
      final inSettings = missing.entries.any(
        (e) =>
            e.value == PermissionAccess.blocked ||
            (e.value == PermissionAccess.askable && _prompted.contains(e.key)),
      );
      if (!await _explain(missing.keys, inSettings: inSettings)) return false;
      if (inSettings) {
        await _permissions.openSettings();
        continue;
      }
      for (final permission in missing.keys) {
        final access = await _prompt(permission);
        if (access == PermissionAccess.askable) _prompted.add(permission);
      }
    }
  }

  Future<Map<DriverPermission, PermissionAccess>> _missing() async {
    final access = {
      DriverPermission.location: await _location.access(),
      DriverPermission.notifications: await _notifications.access(),
    }..removeWhere((_, access) => access.isGranted);
    _prompted.removeWhere((p) => !access.containsKey(p));
    return access;
  }

  Future<PermissionAccess> _prompt(DriverPermission permission) =>
      switch (permission) {
        DriverPermission.location => _location.prompt(),
        DriverPermission.notifications => _notifications.prompt(),
      };

  Future<bool> _explain(
    Iterable<DriverPermission> missing, {
    required bool inSettings,
  }) {
    final l10n = appL10n;
    final icon = missing.contains(DriverPermission.location)
        ? Assets.svgs.locationPin
        : Assets.svgs.bell;
    final both = missing.length > 1;
    final only = missing.first;
    return _dialogs.confirm(
      icon: UniversalImage(path: icon.path),
      title: both ? l10n.kTurnOnLocationAndNotifications : only.title(l10n),
      message: [
        if (both) ...[
          for (final permission in missing) permission.message(l10n),
          inSettings ? l10n.kTurnOnBothInSettings : l10n.kTurnOnBothToContinue,
        ] else if (inSettings)
          only.settingsMessage(l10n)
        else ...[
          only.message(l10n),
          l10n.kTurnOnToContinue,
        ],
      ].join('\n\n'),
      confirmLabel: inSettings ? l10n.kOpenSettings : l10n.kContinue,
      tone: AppDialogTone.neutral,
    );
  }
}
