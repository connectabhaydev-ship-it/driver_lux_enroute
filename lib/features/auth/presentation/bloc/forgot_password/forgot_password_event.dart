part of 'forgot_password_bloc.dart';

@immutable
sealed class ForgotPasswordEvent extends Equatable {
  const ForgotPasswordEvent();
}

@immutable
final class ForgotPasswordSubmitted extends ForgotPasswordEvent {
  const ForgotPasswordSubmitted({required this.mobile});

  final String mobile;

  @override
  List<Object?> get props => [mobile];
}
