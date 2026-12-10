import 'package:flutter/widgets.dart';

import '../../../generated/assets.gen.dart';
import '../../extensions/extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../universal_image.dart';
import 'app_dialog.dart';

/// "New Update Available" dialog (Update Now / Update Later), shown by
/// `AppUpdateGate` after the launch version check.
/// Returns `true` for Update Now; `false` for later, close or tap outside.
///
/// [message] is the server's text (the design's text when null). [force]
/// makes it blocking: no ✕, no Update Later, back and tapping outside do
/// nothing. [onUpdate] runs inside the dialog (spinner on Update Now).
@immutable
abstract final class UpdateAvailableDialog {
  const UpdateAvailableDialog._();

  static Future<bool> show(
    BuildContext context, {
    String? message,
    bool force = false,
    Future<void> Function()? onUpdate,
  }) {
    final l10n = context.l10n;
    return AppDialog.show(
      context,
      key: CommonWidgetKeys.updateAvailableDialog,
      icon: UniversalImage(path: Assets.svgs.import.path),
      tone: AppDialogTone.accent,
      ringedIcon: false,
      title: l10n.kNewUpdateAvailable,
      message: message ?? l10n.kNewUpdateAvailableMessage,
      confirmLabel: l10n.kUpdateNow,
      cancelLabel: force ? null : l10n.kUpdateLater,
      confirmKey: CommonWidgetKeys.updateAvailableUpdateNowButton,
      cancelKey: CommonWidgetKeys.updateAvailableUpdateLaterButton,
      onConfirm: onUpdate,
      dismissible: !force,
    );
  }
}
