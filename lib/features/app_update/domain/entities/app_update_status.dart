import 'package:meta/meta.dart';

import '../../../../core/enums/app_update_type.dart';

/// Response of `GET /api/version/check`.
@immutable
class AppUpdateStatus {
  const AppUpdateStatus({
    this.forceUpdate = false,
    this.optionalUpdate = false,
    this.message,
  });

  static const AppUpdateStatus upToDate = AppUpdateStatus();

  /// This version must be updated before the app can be used.
  final bool forceUpdate;

  /// A newer version exists; updating is up to the user.
  final bool optionalUpdate;

  /// The server's prompt text for this platform; null when it sent none.
  final String? message;

  AppUpdateType get type => AppUpdateType.fromFlags(
    forceUpdate: forceUpdate,
    optionalUpdate: optionalUpdate,
  );
}
