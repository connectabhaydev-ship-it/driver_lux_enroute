part of 'login_bloc.dart';

@immutable
class LoginState extends Equatable {
  const LoginState({this.apiStatus = ApiStatus.initial, this.errorMessage});

  final ApiStatus apiStatus;
  final String? errorMessage;

  LoginState copyWith({
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
  }) => LoginState(
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [apiStatus, errorMessage];
}
