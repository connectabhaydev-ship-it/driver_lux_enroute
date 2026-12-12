import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../generated/assets.gen.dart';
import '../localization/app_l10n.dart';
import '../widgets/dialogs/app_dialog.dart';
import '../widgets/universal_image.dart';
import 'dialog_service/dialog_service.dart';

/// Runtime permissions. When one isn't granted, offers to open the app
/// settings in the app's themed [AppDialog].
/// Native setup (Info.plist strings, Podfile macros, AndroidManifest
/// entries) must be added per permission — see the permission_handler README.
class PermissionService {
  PermissionService(this._dialogService);

  final BaseDialogService _dialogService;

  /// Requests [permission]; returns true if granted (or limited). Otherwise
  /// (denied, permanently denied, restricted) shows the settings dialog.
  Future<bool> request(
    Permission permission, {
    String? title,
    String? message,
  }) async {
    final status = await permission.request();
    if (status.isGranted || status.isLimited) return true;
    return await showOpenSettingsDialog(title: title, message: message) &&
        await isGranted(permission);
  }

  /// True when the system notification prompt would still show (not yet
  /// granted and not permanently denied): the moment for an in-app
  /// explanation first.
  Future<bool> canAskNotifications() => _canAsk(Permission.notification);

  /// A short in-app explanation before a system permission prompt, so the
  /// user knows why to allow; Continue (or closing it) goes on to the prompt.
  /// [icon] is its badge, like the app's other dialogs.
  Future<void> explain({
    required Widget icon,
    required String title,
    required String message,
  }) => _dialogService.confirm(
    icon: icon,
    title: title,
    message: message,
    confirmLabel: appL10n.kContinue,
    tone: AppDialogTone.neutral,
  );

  Future<bool> _canAsk(Permission permission) async =>
      (await permission.status).isDenied;

  Future<bool> isGranted(Permission permission) async {
    final status = await permission.status;
    return status.isGranted || status.isLimited;
  }

  /// "Permission Required" dialog; "Open Settings" opens the app settings.
  /// Completes when the user comes back to the app; true then, so the
  /// caller re-checks the permission. False when they cancel.
  Future<bool> showOpenSettingsDialog({String? title, String? message}) async {
    final l10n = appL10n;
    final openSettings = await _dialogService.confirm(
      icon: UniversalImage(path: Assets.svgs.warning.path),
      title: title ?? l10n.kPermissionRequired,
      message: message ?? l10n.kPermissionRequiredDescription,
      confirmLabel: l10n.kOpenSettings,
      cancelLabel: l10n.kCancel,
      tone: AppDialogTone.neutral,
    );
    return openSettings && await _openSettingsAndWait();
  }

  /// Opens the app settings and waits until the app is shown again. Only a
  /// real hide → show counts (`onShow`), not a resume: pulling down the status
  /// bar or control centre never hides the app, so it can't end the wait.
  Future<bool> _openSettingsAndWait() async {
    final back = Completer<void>();
    final listener = AppLifecycleListener(
      onShow: () {
        if (!back.isCompleted) back.complete();
      },
    );
    try {
      if (!await openAppSettings()) return false;
      await back.future;
      return true;
    } finally {
      listener.dispose();
    }
  }
}
