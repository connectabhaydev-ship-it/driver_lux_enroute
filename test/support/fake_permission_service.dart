import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:flutter/widgets.dart';

/// [PermissionService] without the platform plugin: nothing left to ask, so
/// screens skip their explanation dialogs.
class FakePermissionService implements PermissionService {
  /// Calls of [explain].
  int explained = 0;

  @override
  Future<void> explain({
    required Widget icon,
    required String title,
    required String message,
  }) async => explained++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
