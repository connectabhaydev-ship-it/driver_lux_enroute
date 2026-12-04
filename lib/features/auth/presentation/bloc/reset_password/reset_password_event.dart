part of 'reset_password_bloc.dart';

@immutable
sealed class ResetPasswordEvent extends Equatable {
  const ResetPasswordEvent();
}

@immutable
final class ResetPasswordSubmitted extends ResetPasswordEvent {
  const ResetPasswordSubmitted({
    required this.mobile,
    required this.resetToken,
    required this.password,
  });

  final String mobile;
  final String resetToken;
  final String password;

  @override
  List<Object?> get props => [mobile, resetToken, password];
}
