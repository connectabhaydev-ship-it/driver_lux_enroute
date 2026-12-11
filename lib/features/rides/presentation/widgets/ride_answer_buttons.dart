import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// Reject / Accept side by side on a ride request (its card and the offer
/// dialog). [sending] is the answer in flight: its button spins, both are off.
class RideAnswerButtons extends StatelessWidget {
  const RideAnswerButtons({
    required this.onAccept,
    required this.onReject,
    required this.acceptKey,
    required this.rejectKey,
    this.sending,
    super.key,
  });

  final VoidCallback onAccept;
  final VoidCallback onReject;
  final Key acceptKey;
  final Key rejectKey;
  final DriverStatus? sending;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = sending != null;
    return Row(
      children: [
        Expanded(
          child: AppButton.destructive(
            key: rejectKey,
            label: l10n.kReject,
            expand: false,
            isLoading: sending == DriverStatus.reject,
            onPressed: busy ? null : onReject,
          ),
        ),
        AppSpacing.hGapMd,
        Expanded(
          child: AppButton.success(
            key: acceptKey,
            label: l10n.kAccept,
            expand: false,
            isLoading: sending == DriverStatus.accept,
            onPressed: busy ? null : onAccept,
          ),
        ),
      ],
    );
  }
}
