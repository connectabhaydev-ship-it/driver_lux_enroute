import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';

/// Red, centred "Cancel" link that gives a ride up (Ride Details, Active
/// Ride). Shows a small spinner while [RideAssignmentCubit] sends the answer.
/// Right under a button it needs no gap: its line height already spaces it.
class CancelRideLink extends StatelessWidget {
  const CancelRideLink({
    required this.linkKey,
    required this.label,
    required this.onTap,
    super.key,
  });

  /// Appium key of the link itself.
  final Key linkKey;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) => BlocSelector<RideAssignmentCubit, RideAssignmentState, bool>(
    selector: (state) => state.apiStatus.isLoading,
    builder: (context, cancelling) => Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Keeps its space while hidden, so the spinner never touches the
          // button above and the page end doesn't jump.
          Visibility(
            visible: !cancelling,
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
          if (cancelling) const AppLoadingIndicator(size: AppLoadingSize.small),
        ],
      ),
    ),
  );
}
