import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../injection_container.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';

/// Toasts the driver's answer on a ride (accept / reject / cancel): the
/// server's message, else the action's own; failures show the error. Then
/// calls [onSuccess] or [onError]. Shared by Upcoming Rides, Ride Request
/// and Ride Details.
class RideAssignmentListener extends StatelessWidget {
  const RideAssignmentListener({
    required this.child,
    this.onSuccess,
    this.onError,
    super.key,
  });

  final Widget child;
  final ValueChanged<RideAssignmentState>? onSuccess;
  final VoidCallback? onError;

  @override
  Widget build(BuildContext context) =>
      BlocListener<RideAssignmentCubit, RideAssignmentState>(
        listenWhen: (a, b) => a.apiStatus != b.apiStatus,
        listener: (context, state) {
          if (state.apiStatus.isSuccess) {
            final message = state.successMessage ?? '';
            alertService.showSuccessMessage(
              message.isEmpty
                  ? (state.action ?? DriverStatus.cancel).doneMessage(
                      context.l10n,
                    )
                  : message,
            );
            onSuccess?.call(state);
          } else if (state.errorMessage case final message?) {
            alertService.showErrorMessage(message);
            onError?.call();
          }
        },
        child: child,
      );
}
