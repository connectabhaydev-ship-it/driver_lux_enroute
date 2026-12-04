part of 'sign_up_bloc.dart';

@immutable
class SignUpState extends Equatable {
  const SignUpState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.message,
  });

  final ApiStatus apiStatus;
  final String? errorMessage;

  /// Server message after the code is sent (shown as a success toast).
  final String? message;

  SignUpState copyWith({
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
    String? message,
  }) => SignUpState(
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    message: message ?? this.message,
  );

  @override
  List<Object?> get props => [apiStatus, errorMessage, message];
}
