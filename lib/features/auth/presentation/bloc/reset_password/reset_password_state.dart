part of 'reset_password_bloc.dart';

@immutable
class ResetPasswordState extends Equatable {
  const ResetPasswordState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  final ApiStatus apiStatus;
  final String? errorMessage;

  /// The server's readable message; empty when it sent only "Success".
  final String? successMessage;

  ResetPasswordState copyWith({
    ApiStatus? apiStatus,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccessMessage = false,
  }) => ResetPasswordState(
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    successMessage: clearSuccessMessage
        ? null
        : successMessage ?? this.successMessage,
  );

  @override
  List<Object?> get props => [apiStatus, errorMessage, successMessage];
}
