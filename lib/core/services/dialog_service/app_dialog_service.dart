import 'package:flutter/widgets.dart';

import '../../widgets/dialogs/app_dialog.dart';
import '../navigation_service/navigation_service.dart';
import 'base_dialog_service.dart';

/// [BaseDialogService] showing [AppDialog] on the global navigator.
class AppDialogService implements BaseDialogService {
  AppDialogService(this._navigation);

  final BaseNavigationService _navigation;

  @override
  Future<bool> confirm({
    Widget? icon,
    Widget? illustration,
    required String title,
    required String message,
    required String confirmLabel,
    String? cancelLabel,
    AppDialogTone tone = AppDialogTone.destructive,
    bool ringedIcon = true,
  }) async {
    final context = _navigation.navigatorStateKey.currentContext;
    if (context == null) return false;
    return AppDialog.show(
      context,
      icon: icon,
      illustration: illustration,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      tone: tone,
      ringedIcon: ringedIcon,
    );
  }
}
