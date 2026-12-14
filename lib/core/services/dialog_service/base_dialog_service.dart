import 'package:flutter/widgets.dart';

import '../../widgets/dialogs/app_dialog.dart';

/// Confirmation dialogs without a `BuildContext` (blocs, services).
/// In widgets, call `AppDialog.show(context, ...)` directly.
abstract interface class BaseDialogService {
  /// Shows [AppDialog]; `true` for the main action, `false` otherwise
  /// (also when no navigator is mounted).
  /// No icon badge when [icon] is null.
  Future<bool> confirm({
    Widget? icon,
    Widget? illustration,
    required String title,
    required String message,
    required String confirmLabel,
    String? cancelLabel,
    AppDialogTone tone,
    bool ringedIcon,
  });
}
