part of 'forgot_password_bloc.dart';

@immutable
class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.message,
  });

  final ApiStatus apiStatus;
  final String? errorMessage;

  /// Server message after the code is sent (shown as a success toast).
  final String? message;

  ForgotPasswordState copyWith({
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
    String? message,
  }) => ForgotPasswordState(
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    message: message ?? this.message,
  );

  @override
  List<Object?> get props => [apiStatus, errorMessage, message];
}
