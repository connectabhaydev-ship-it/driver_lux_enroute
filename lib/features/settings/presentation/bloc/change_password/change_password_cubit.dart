import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../../auth/domain/entities/change_password_param.dart';
import '../../../../auth/domain/use_cases/auth_use_case.dart';

part 'change_password_state.dart';

/// Settings → Change Password: `POST /api/auth/driver/password/change`.
// cache: off — passwords, never persisted
class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit({required this._authUseCase})
    : super(const ChangePasswordState());

  final AuthUseCase _authUseCase;

  Future<void> submit({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (state.apiStatus.isLoading) return;
    // Clears old messages so a repeated one still toasts.
    emit(const ChangePasswordState(apiStatus: ApiStatus.loading));
    final result = await _authUseCase.changePassword(
      ChangePasswordParams(oldPassword: oldPassword, newPassword: newPassword),
    );
    if (isClosed) return;
    result.fold(
      (e) => emit(
        // A cancelled request is not an error.
        e is RequestCancelledException
            ? const ChangePasswordState()
            : ChangePasswordState(
                apiStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
      ),
      (message) => emit(
        ChangePasswordState(
          apiStatus: ApiStatus.success,
          successMessage: message,
        ),
      ),
    );
  }
}
