import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../domain/use_cases/auth_use_case.dart';

part 'forgot_password_event.dart';
part 'forgot_password_state.dart';

// cache: off — auth flow with credentials, never persisted
class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  ForgotPasswordBloc({required this._authUseCase})
    : super(const ForgotPasswordState()) {
    on<ForgotPasswordSubmitted>(_onSubmitted);
  }

  final AuthUseCase _authUseCase;

  Future<void> _onSubmitted(
    ForgotPasswordSubmitted event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final result = await _authUseCase.forgotPassword(event.mobile);
    result.fold(
      (e) => _fail(e, emit),
      (message) =>
          emit(state.copyWith(apiStatus: ApiStatus.success, message: message)),
    );
  }

  /// A cancelled request is not an error; anything else shows its message.
  void _fail(Exception e, Emitter<ForgotPasswordState> emit) {
    if (e is RequestCancelledException) {
      emit(state.copyWith(apiStatus: ApiStatus.initial));
      return;
    }
    emit(
      state.copyWith(apiStatus: ApiStatus.error, errorMessage: e.toString()),
    );
  }
}
