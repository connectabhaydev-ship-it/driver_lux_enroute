import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_map_services.dart';
import '../../support/fake_notification_service.dart';
import '../../support/fake_permission_service.dart';

/// Records each dialog; closes it (false) once [answers] run out.
class _Dialogs implements BaseDialogService {
  final List<({String title, String message, String button})> shown = [];
  int answers = 0;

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
    shown.add((title: title, message: message, button: confirmLabel));
    return shown.length <= answers;
  }
}

/// [onOpen] is what the driver changes in the settings.
class _Settings extends FakePermissionService {
  VoidCallback? onOpen;
  int opened = 0;

  @override
  Future<bool> openSettings() async {
    opened++;
    onOpen?.call();
    return true;
  }
}

void main() {
  late FakeLocationService location;
  late FakeNotificationService notifications;
  late _Settings settings;
  late _Dialogs dialogs;
  late AppDriverPermissionService service;
  final l10n = lookupAppLocalizations(AppLocale.fallbackLocale);

  setUp(() {
    location = FakeLocationService();
    notifications = FakeNotificationService();
    settings = _Settings();
    dialogs = _Dialogs();
    service = AppDriverPermissionService(
      location,
      notifications,
      settings,
      dialogs,
    );
  });

  test('both on: the ride goes on without a dialog', () async {
    expect(await service.ensureForRide(), isTrue);
    expect(dialogs.shown, isEmpty);
  });

  test('both off: explains both, prompts for both, goes on', () async {
    location.accessNow = PermissionAccess.askable;
    notifications.accessNow = PermissionAccess.askable;
    dialogs.answers = 1;
    expect(await service.ensureForRide(), isTrue);
    expect(dialogs.shown.single.title, l10n.kTurnOnLocationAndNotifications);
    expect(dialogs.shown.single.button, l10n.kContinue);
    expect(
      dialogs.shown.single.message,
      allOf(
        contains(l10n.kLocationRationaleMessage),
        contains(l10n.kNotificationRationaleMessage),
      ),
    );
    expect((location.prompts, notifications.prompts), (1, 1));
  });

  test('only what is missing is explained and asked', () async {
    notifications.accessNow = PermissionAccess.askable;
    dialogs.answers = 1;
    expect(await service.ensureForRide(), isTrue);
    expect(dialogs.shown.single.title, l10n.kTurnOnNotifications);
    expect(
      dialogs.shown.single.message,
      isNot(contains(l10n.kLocationRationaleMessage)),
    );
    expect((location.prompts, notifications.prompts), (0, 1));
  });

  test('closing the dialog stops the step', () async {
    location.accessNow = PermissionAccess.askable;
    expect(await service.ensureForRide(), isFalse);
    expect(location.prompts, 0);
  });

  test('refused at the prompt: asks again, now through the settings', () async {
    location
      ..accessNow = PermissionAccess.askable
      ..afterPrompt = PermissionAccess.askable;
    settings.onOpen = () => location.accessNow = PermissionAccess.granted;
    dialogs.answers = 2;
    expect(await service.ensureForRide(), isTrue);
    expect(
      [for (final d in dialogs.shown) d.button],
      [l10n.kContinue, l10n.kOpenSettings],
    );
    expect(settings.opened, 1);
  });

  test('back from the settings with nothing changed: still stopped', () async {
    notifications.accessNow = PermissionAccess.blocked;
    dialogs.answers = 1;
    expect(await service.ensureForRide(), isFalse);
    expect(settings.opened, 1);
    expect(notifications.prompts, 0);
    expect(dialogs.shown, hasLength(2));
  });

  test('GPS off is prompted again, never sent to the app settings', () async {
    location
      ..accessNow = PermissionAccess.serviceOff
      ..afterPrompt = PermissionAccess.serviceOff;
    dialogs.answers = 2;
    expect(await service.ensureForRide(), isFalse);
    expect((location.prompts, settings.opened), (2, 0));
  });

  test(
    'the dashboard asks each once and adds nothing after a refusal',
    () async {
      location.point = null;
      notifications
        ..accessNow = PermissionAccess.askable
        ..afterPrompt = PermissionAccess.askable;
      await service.requestAll();
      expect(location.permissionRequests, 1);
      expect((settings.explained, notifications.permissionRequests), (1, 1));
      expect((dialogs.shown.length, settings.opened), (0, 0));
    },
  );

  test('notifications refused for good are not explained first', () async {
    notifications.accessNow = PermissionAccess.blocked;
    await service.requestAll();
    expect((settings.explained, notifications.permissionRequests), (0, 1));
  });

  test('settled waits for the open requests only', () async {
    await service.settled;
    var settled = false;
    final asking = service.requestAll();
    final waiting = service.settled.then((_) => settled = true);
    expect(settled, isFalse);
    await asking;
    await waiting;
    expect(notifications.permissionRequests, 1);
    await service.settled;
  });
}
