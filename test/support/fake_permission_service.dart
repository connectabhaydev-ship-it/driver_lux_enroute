import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:flutter/widgets.dart';

/// [PermissionService] without the platform plugin: nothing left to ask, so
/// screens skip their explanation dialogs.
class FakePermissionService implements PermissionService {
  @override
  Future<bool> canAskNotifications() async => false;

  @override
  Future<void> explain({
    required Widget icon,
    required String title,
    required String message,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
