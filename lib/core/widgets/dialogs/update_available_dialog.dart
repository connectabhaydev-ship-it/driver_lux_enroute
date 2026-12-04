import 'package:flutter/widgets.dart';

import '../../../generated/assets.gen.dart';
import '../../extensions/extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../universal_image.dart';
import 'app_dialog.dart';

/// "New Update Available" dialog: Update Now or Update Later.
/// Returns `true` for Update Now; `false` for later, close or tap outside.
@immutable
abstract final class UpdateAvailableDialog {
  const UpdateAvailableDialog._();

  // TODO(update): decide when to show it (version check) and open the
  // store listing on Update Now.
  static Future<bool> show(BuildContext context) {
    final l10n = context.l10n;
    return AppDialog.show(
      context,
      key: CommonWidgetKeys.updateAvailableDialog,
      icon: UniversalImage(path: Assets.svgs.import.path),
      tone: AppDialogTone.accent,
      ringedIcon: false,
      title: l10n.kNewUpdateAvailable,
      message: l10n.kNewUpdateAvailableMessage,
      confirmLabel: l10n.kUpdateNow,
      cancelLabel: l10n.kUpdateLater,
      confirmKey: CommonWidgetKeys.updateAvailableUpdateNowButton,
      cancelKey: CommonWidgetKeys.updateAvailableUpdateLaterButton,
    );
  }
}
