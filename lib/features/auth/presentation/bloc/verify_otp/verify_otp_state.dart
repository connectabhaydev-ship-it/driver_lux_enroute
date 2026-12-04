part of 'verify_otp_bloc.dart';

@immutable
class VerifyOtpState extends Equatable {
  const VerifyOtpState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.otpToken,
    this.resendMessage,
  });

  final ApiStatus apiStatus;
  final String? errorMessage;

  /// Single-use token from `/api/otp/verify`; kept so a failed sign-up can
  /// retry without re-verifying the (already used) code.
  final String? otpToken;

  /// Server message after a resend (shown as a success toast).
  final String? resendMessage;

  VerifyOtpState copyWith({
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
    String? otpToken,
    String? resendMessage,
    bool clearResendMessage = false,
  }) => VerifyOtpState(
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    otpToken: otpToken ?? this.otpToken,
    resendMessage: clearResendMessage
        ? null
        : resendMessage ?? this.resendMessage,
  );

  @override
  List<Object?> get props => [apiStatus, errorMessage, otpToken, resendMessage];
}
