import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../../auth/domain/entities/resend_otp_param.dart';
import '../../../../auth/domain/entities/verify_otp_param.dart';
import '../../../../auth/domain/use_cases/auth_use_case.dart';
import '../../../domain/entities/update_profile_param.dart';
import '../../../domain/use_cases/profile_use_case.dart';

part 'change_contact_state.dart';

/// The change email / phone sheet, following the API (same flow for both):
/// [sendCode] (`/api/driver/verify` that it's not registered, then `DU` code
/// to the new email / number) → [verifyCode]
/// (`/api/otp/verify`) → `PUT /api/driver {email | mobile, otpToken}`.
/// The repository merges the saved driver into the session.
// cache: off — one-time codes and tokens, never persisted
class ChangeContactCubit extends Cubit<ChangeContactState> {
  ChangeContactCubit({
    required this._profileUseCase,
    required this._authUseCase,
  }) : super(const ChangeContactState());

  final ProfileUseCase _profileUseCase;
  final AuthUseCase _authUseCase;

  /// Checks the new [value] isn't registered (like sign-up), then sends the
  /// `DU` code to it. A number includes its country code.
  Future<void> sendCode(OtpChannel channel, String value) async {
    if (state.apiStatus.isLoading) return;
    final target = value.trim();
    _loading();
    final result = await _authUseCase.requestContactChangeOtp(
      _sendParams(channel, target),
    );
    if (isClosed) return;
    result.fold(
      _fail,
      (message) => emit(
        ChangeContactState(
          step: ContactChangeStep.verifyCode,
          channel: channel,
          value: target,
          codeSentMessage: message,
        ),
      ),
    );
  }

  /// Sends a new code to the same value; the timer widget restarts itself.
  Future<void> resendCode() async {
    final channel = state.channel;
    final value = state.value;
    if (channel == null || value == null) return;
    emit(state.copyWith(clearMessages: true));
    final result = await _authUseCase.resendOtp(_sendParams(channel, value));
    if (isClosed) return;
    result.fold(
      _fail,
      (message) =>
          emit(state.copyWith(codeSentMessage: message, clearOtpToken: true)),
    );
  }

  /// Verifies [otp], then saves the new value. A code is single-use, so the
  /// token is kept and reused if only the save failed.
  Future<void> verifyCode(String otp) async {
    final channel = state.channel;
    final value = state.value;
    if (channel == null || value == null || state.apiStatus.isLoading) return;
    _loading();
    var token = state.otpToken;
    if (token == null) {
      final result = await _authUseCase.verifyOtp(
        channel.isEmail
            ? VerifyOtpParams(email: value, otp: otp, purpose: _purpose)
            : VerifyOtpParams(mobile: value, otp: otp, purpose: _purpose),
      );
      if (isClosed) return;
      token = result.fold((e) {
        _fail(e);
        return null;
      }, (t) => t);
      if (token == null) return;
      emit(state.copyWith(otpToken: token));
    }
    await _save(
      channel.isEmail
          ? UpdateProfileParams(email: value, otpToken: token)
          : UpdateProfileParams(mobile: value, otpToken: token),
    );
  }

  /// Back to entering the value ("Edit email" / "Edit number").
  void editValue() => emit(const ChangeContactState());

  static const _purpose = OtpPurpose.updateUser;

  static ResendOtpParams _sendParams(OtpChannel channel, String value) =>
      channel.isEmail
      ? ResendOtpParams(email: value, purpose: _purpose)
      : ResendOtpParams(mobile: value, purpose: _purpose);

  Future<void> _save(UpdateProfileParams params) async {
    final result = await _profileUseCase.updateProfile(params);
    if (isClosed) return;
    result.fold(
      _fail,
      (saved) => emit(
        state.copyWith(
          apiStatus: ApiStatus.success,
          savedMessage: saved.message,
        ),
      ),
    );
  }

  /// Clears old messages so a repeated one still toasts.
  void _loading() => emit(
    state.copyWith(
      apiStatus: ApiStatus.loading,
      clearError: true,
      clearMessages: true,
    ),
  );

  /// A cancelled request is not an error; anything else shows its message.
  void _fail(Exception e) => emit(
    e is RequestCancelledException
        ? state.copyWith(apiStatus: ApiStatus.initial)
        : state.copyWith(
            apiStatus: ApiStatus.error,
            errorMessage: e.toString(),
          ),
  );
}
