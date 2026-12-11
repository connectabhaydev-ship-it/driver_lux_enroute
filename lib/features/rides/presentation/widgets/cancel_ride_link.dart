import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/network.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';
import 'decline_ride_link.dart';

/// "Cancel Ride" [DeclineRideLink] that gives a ride up (Ride Details, Active
/// Ride). Loading while [RideAssignmentCubit] sends the answer.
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
  Widget build(BuildContext context) =>
      BlocSelector<RideAssignmentCubit, RideAssignmentState, bool>(
        selector: (state) => state.apiStatus.isLoading,
        builder: (_, cancelling) => DeclineRideLink(
          linkKey: linkKey,
          label: label,
          onTap: onTap,
          loading: cancelling,
        ),
      );
}
