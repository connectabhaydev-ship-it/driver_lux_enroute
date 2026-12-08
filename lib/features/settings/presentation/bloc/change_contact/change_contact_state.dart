part of 'change_contact_cubit.dart';

@immutable
class ChangeContactState extends Equatable {
  const ChangeContactState({
    this.step = ContactChangeStep.enterValue,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.channel,
    this.value,
    this.otpToken,
    this.codeSentMessage,
    this.savedMessage,
  });

  final ContactChangeStep step;
  final ApiStatus apiStatus;
  final String? errorMessage;

  /// Whether [value] is an email or a phone number.
  final OtpChannel? channel;

  /// The new email or number (with country code) the code was sent to.
  final String? value;

  /// Single-use token from `/api/otp/verify`, kept for a save retry.
  final String? otpToken;

  /// Server message after (re)sending the code, shown as a success toast.
  final String? codeSentMessage;

  /// The server's readable message once saved (`''` for a plain "Success").
  final String? savedMessage;

  ChangeContactState copyWith({
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
    String? otpToken,
    bool clearOtpToken = false,
    String? codeSentMessage,
    String? savedMessage,
    bool clearMessages = false,
  }) => ChangeContactState(
    step: step,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    channel: channel,
    value: value,
    otpToken: clearOtpToken ? null : otpToken ?? this.otpToken,
    codeSentMessage: clearMessages
        ? null
        : codeSentMessage ?? this.codeSentMessage,
    savedMessage: clearMessages ? null : savedMessage ?? this.savedMessage,
  );

  @override
  List<Object?> get props => [
    step,
    apiStatus,
    errorMessage,
    channel,
    value,
    otpToken,
    codeSentMessage,
    savedMessage,
  ];
}
