import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../domain/entities/register_driver_param.dart';
import '../../../domain/entities/sign_up_param.dart';
import '../../../domain/use_cases/auth_use_case.dart';

part 'vehicle_details_event.dart';
part 'vehicle_details_state.dart';

/// Sign-up step 3: vehicle type + picked document images; Continue uploads
/// the images and registers the driver.
// cache: off — sign-up form with credentials and local files, never persisted
class VehicleDetailsBloc
    extends Bloc<VehicleDetailsEvent, VehicleDetailsState> {
  VehicleDetailsBloc({required this._authUseCase})
    : super(const VehicleDetailsState()) {
    on<VehicleTypeSelected>(
      (event, emit) => emit(state.copyWith(vehicleType: event.type)),
    );
    on<DocumentPicked>(
      (event, emit) => emit(
        state.copyWith(
          documents: {...state.documents, event.document: event.path},
        ),
      ),
    );
    on<VehicleDetailsSubmitted>(_onSubmitted);
  }

  final AuthUseCase _authUseCase;

  Future<void> _onSubmitted(
    VehicleDetailsSubmitted event,
    Emitter<VehicleDetailsState> emit,
  ) async {
    final type = state.vehicleType;
    // The screen validates first; this only guards against a stray submit.
    if (type == null || state.missingDocument != null) return;
    emit(
      state.copyWith(
        apiStatus: ApiStatus.loading,
        clearError: true,
        clearMessage: true,
      ),
    );
    final result = await _authUseCase.registerDriver(
      RegisterDriverParams(
        account: event.account,
        vehicleType: type,
        vehicleMakerType: event.vehicleMakerType,
        vehiclePlateNumber: event.vehiclePlateNumber,
        documents: state.documents,
      ),
    );
    result.fold(
      (e) => e is RequestCancelledException
          ? emit(state.copyWith(apiStatus: ApiStatus.initial))
          : emit(
              state.copyWith(
                apiStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
            ),
      (message) =>
          emit(state.copyWith(apiStatus: ApiStatus.success, message: message)),
    );
  }
}
