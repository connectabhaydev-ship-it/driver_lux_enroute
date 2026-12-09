import 'package:flutter/widgets.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// "Cancel Ride — Are you sure you want to cancel this ride?" with a red
/// "Yes, Cancel" (same dialog as the customer app). True when the driver
/// confirms.
Future<bool> confirmCancelRide(BuildContext context) {
  final l10n = context.l10n;
  return AppDialog.show(
    context,
    key: RidesWidgetKeys.cancelDialog,
    icon: UniversalImage(path: Assets.svgs.cross.path),
    title: l10n.kCancelRide,
    message: l10n.kCancelRideMessage,
    confirmLabel: l10n.kYesCancel,
    confirmKey: RidesWidgetKeys.cancelConfirmButton,
  );
}

/// "Reject Ride — Are you sure you want to reject this ride request?" with a
/// red "Yes, Reject" (same dialog shape as [confirmCancelRide]). True when the
/// driver confirms.
Future<bool> confirmRejectRide(BuildContext context) {
  final l10n = context.l10n;
  return AppDialog.show(
    context,
    key: RidesWidgetKeys.rejectDialog,
    icon: UniversalImage(path: Assets.svgs.cross.path),
    title: l10n.kRejectRide,
    message: l10n.kRejectRideMessage,
    confirmLabel: l10n.kYesReject,
    confirmKey: RidesWidgetKeys.rejectConfirmButton,
  );
}
