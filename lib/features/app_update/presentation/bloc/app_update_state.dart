import 'package:flutter/foundation.dart';

import '../../../../core/enums/app_update_type.dart';

@immutable
class AppUpdateState {
  const AppUpdateState({this.type = AppUpdateType.none, this.message});

  final AppUpdateType type;

  /// The server's prompt text; the dialog's own text when null.
  final String? message;
}
