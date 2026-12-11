import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// Red, centred link that rejects or cancels a ride, right under the primary
/// button (no gap: its line height already spaces it). Shows a small spinner
/// while [loading].
class DeclineRideLink extends StatelessWidget {
  const DeclineRideLink({
    required this.linkKey,
    required this.label,
    required this.onTap,
    required this.loading,
    super.key,
  });

  /// Appium key of the link itself.
  final Key linkKey;
  final String label;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // Keeps its space while hidden, so the spinner never touches the
        // button above and the layout doesn't jump.
        Visibility(
          visible: !loading,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: AppTextLink(
            key: linkKey,
            text: label,
            color: context.colors.error,
            style: AppTextStyles.button,
            onTap: onTap,
          ),
        ),
        if (loading) const AppLoadingIndicator(size: AppLoadingSize.small),
      ],
    ),
  );
}
