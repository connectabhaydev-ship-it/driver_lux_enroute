import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../../auth/domain/entities/driver_entity.dart';
import '../../../../auth/domain/use_cases/auth_use_case.dart';
import '../../../domain/entities/update_profile_param.dart';
import '../../../domain/use_cases/profile_use_case.dart';

part 'driver_details_state.dart';

/// Driver Details: the signed-in driver, read from the stored session (no
/// API on open). [updateProfile] saves the edit form and [updatePhoto] the
/// profile photo (`PUT /api/driver`); both merge the result into the session.
// cache: off — the driver is already persisted in the secure session
class DriverDetailsCubit extends Cubit<DriverDetailsState> {
  DriverDetailsCubit({
    required this._profileUseCase,
    required this._authUseCase,
  }) : super(DriverDetailsState(driver: _authUseCase.currentDriver));

  final ProfileUseCase _profileUseCase;
  final AuthUseCase _authUseCase;

  /// Re-reads the stored driver (no API), e.g. after another screen saved it.
  void syncFromSession() {
    final driver = _authUseCase.currentDriver;
    if (driver != null && driver != state.driver) {
      emit(state.copyWith(driver: driver));
    }
  }

  /// Saves the profile; success carries the server's readable message
  /// (`''` for a plain "Success"), failure the error message.
  Future<void> updateProfile(UpdateProfileParams params) async {
    if (state.apiStatus.isLoading) return;
    emit(
      state.copyWith(
        apiStatus: ApiStatus.loading,
        clearError: true,
        clearSuccessMessage: true,
      ),
    );
    final result = await _profileUseCase.updateProfile(params);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        e is RequestCancelledException
            ? state.copyWith(apiStatus: ApiStatus.initial)
            : state.copyWith(
                apiStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
      ),
      (saved) => emit(
        state.copyWith(
          driver: saved.driver,
          apiStatus: ApiStatus.success,
          successMessage: saved.message,
        ),
      ),
    );
  }

  /// Uploads the picked photo and saves its URL. Reports through
  /// [DriverDetailsState.photoStatus] with the same message fields as
  /// [updateProfile].
  Future<void> updatePhoto(String filePath) async {
    if (state.photoStatus.isLoading) return;
    emit(
      state.copyWith(
        photoStatus: ApiStatus.loading,
        clearError: true,
        clearSuccessMessage: true,
      ),
    );
    final result = await _profileUseCase.updateProfilePhoto(filePath);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        e is RequestCancelledException
            ? state.copyWith(photoStatus: ApiStatus.initial)
            : state.copyWith(
                photoStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
      ),
      (saved) => emit(
        state.copyWith(
          driver: saved.driver,
          photoStatus: ApiStatus.success,
          successMessage: saved.message,
        ),
      ),
    );
  }
}
