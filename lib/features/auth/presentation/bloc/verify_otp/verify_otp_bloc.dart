import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../domain/entities/resend_otp_param.dart';
import '../../../domain/entities/verify_otp_param.dart';
import '../../../domain/use_cases/auth_use_case.dart';

part 'verify_otp_event.dart';
part 'verify_otp_state.dart';

// cache: off — auth flow with credentials, never persisted
class VerifyOtpBloc extends Bloc<VerifyOtpEvent, VerifyOtpState> {
  VerifyOtpBloc({required this._authUseCase}) : super(const VerifyOtpState()) {
    on<VerifyOtpSubmitted>(_onSubmitted);
    on<ResendOtpRequested>(_onResend);
  }

  final AuthUseCase _authUseCase;

  Future<void> _onSubmitted(
    VerifyOtpSubmitted event,
    Emitter<VerifyOtpState> emit,
  ) async {
    emit(
      state.copyWith(
        apiStatus: ApiStatus.loading,
        clearError: true,
        clearResendMessage: true,
      ),
    );
    // A code is single-use: reuse the token if a later step failed.
    var token = state.otpToken;
    if (token == null) {
      final result = await _authUseCase.verifyOtp(
        VerifyOtpParams(
          mobile: event.mobile,
          otp: event.otp,
          purpose: event.purpose,
        ),
      );
      token = result.fold((e) {
        _fail(e, emit);
        return null;
      }, (t) => t);
      if (token == null) return;
    }
    // Sign-up continues to Vehicle Details with the token; reset to the
    // new-password screen.
    emit(state.copyWith(apiStatus: ApiStatus.success, otpToken: token));
  }

  /// Resend success sets [VerifyOtpState.resendMessage] (cleared first so the
  /// same message toasts again); failures set [VerifyOtpState.errorMessage].
  /// The timer widget restarts on its own.
  Future<void> _onResend(
    ResendOtpRequested event,
    Emitter<VerifyOtpState> emit,
  ) async {
    emit(state.copyWith(clearResendMessage: true, clearError: true));
    final result = await _authUseCase.resendOtp(
      ResendOtpParams(mobile: event.mobile, purpose: event.purpose),
    );
    result.fold(
      (e) => _fail(e, emit),
      (message) =>
          emit(state.copyWith(clearError: true, resendMessage: message)),
    );
  }

  /// A cancelled request is not an error; anything else shows its message.
  void _fail(Exception e, Emitter<VerifyOtpState> emit) {
    if (e is RequestCancelledException) {
      emit(state.copyWith(apiStatus: ApiStatus.initial));
      return;
    }
    emit(
      state.copyWith(apiStatus: ApiStatus.error, errorMessage: e.toString()),
    );
  }
}
