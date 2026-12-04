part of 'sign_up_bloc.dart';

@immutable
sealed class SignUpEvent extends Equatable {
  const SignUpEvent();
}

@immutable
final class SignUpSubmitted extends SignUpEvent {
  const SignUpSubmitted(this.params);

  final SignUpParams params;

  @override
  List<Object?> get props => [
    params.fullName,
    params.email,
    params.phone,
    params.password,
  ];
}
