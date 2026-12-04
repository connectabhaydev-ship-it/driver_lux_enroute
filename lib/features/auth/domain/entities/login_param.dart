import 'package:meta/meta.dart';

@immutable
class LoginParams {
  const LoginParams({required this.email, required this.password});
  final String email;
  final String password;
}
