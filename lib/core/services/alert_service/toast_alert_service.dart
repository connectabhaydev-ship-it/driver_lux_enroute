import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import '../../design_system/design_system.dart';
import '../../widgets/status/app_toast.dart';
import 'base_alert_service.dart';

/// [BaseAlertService] that shows the app's [AppToast] through
/// `toastification` (overlay, stacking, enter/exit animation). Needs a
/// `ToastificationWrapper` above `MaterialApp` (see `app.dart`).
///
/// One toast at a time: a new one replaces the current. The countdown lives
/// in [AppToast] (it pauses while held), so no package timer is set.
class ToastAlertService implements BaseAlertService {
  /// Id of the most recent [_show] call; older pending calls are dropped.
  int _latestRequest = 0;

  @override
  void showAlert(String message, {String? title}) =>
      _show(message: message, title: title, tone: AppTone.warning);

  @override
  void showErrorMessage(
    String message, {
    Duration? duration,
    DismissDirection? dismissDirection,
  }) => _show(message: message, tone: AppTone.error, duration: duration);

  @override
  void showSuccessMessage(
    String message, {
    Duration? duration,
    DismissDirection? dismissDirection,
  }) => _show(message: message, tone: AppTone.success, duration: duration);

  void _show({
    required String message,
    required AppTone tone,
    String? title,
    Duration? duration,
  }) {
    // Several calls in one frame (e.g. offline → online flap) would each
    // schedule a toast; only the latest one is shown.
    final request = ++_latestRequest;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (request != _latestRequest) return;
      toastification.dismissAll();
      toastification.showCustom(
        alignment: Alignment.topCenter,
        animationDuration: AppMotion.normal,
        builder: (_, item) => AppToast(
          dismissibleKey: ObjectKey(item),
          message: message,
          title: title,
          tone: tone,
          duration: duration ?? AppMotion.toastDuration,
          onDismiss: (animate) =>
              toastification.dismiss(item, showRemoveAnimation: animate),
        ),
      );
    });
  }
}
