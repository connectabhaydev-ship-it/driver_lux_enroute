import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../domain/entities/reset_password_param.dart';
import '../../../domain/use_cases/auth_use_case.dart';

part 'reset_password_event.dart';
part 'reset_password_state.dart';

// cache: off — auth flow with credentials, never persisted
class ResetPasswordBloc extends Bloc<ResetPasswordEvent, ResetPasswordState> {
  ResetPasswordBloc({required this._authUseCase})
    : super(const ResetPasswordState()) {
    on<ResetPasswordSubmitted>(_onSubmitted);
  }

  final AuthUseCase _authUseCase;

  Future<void> _onSubmitted(
    ResetPasswordSubmitted event,
    Emitter<ResetPasswordState> emit,
  ) async {
    emit(
      state.copyWith(
        apiStatus: ApiStatus.loading,
        clearError: true,
        clearSuccessMessage: true,
      ),
    );
    final result = await _authUseCase.resetPassword(
      ResetPasswordParams(
        mobile: event.mobile,
        resetToken: event.resetToken,
        password: event.password,
      ),
    );
    result.fold(
      (e) => _fail(e, emit),
      (message) => emit(
        state.copyWith(apiStatus: ApiStatus.success, successMessage: message),
      ),
    );
  }

  /// A cancelled request is not an error; anything else shows its message.
  void _fail(Exception e, Emitter<ResetPasswordState> emit) {
    if (e is RequestCancelledException) {
      emit(state.copyWith(apiStatus: ApiStatus.initial));
      return;
    }
    emit(
      state.copyWith(apiStatus: ApiStatus.error, errorMessage: e.toString()),
    );
  }
}
