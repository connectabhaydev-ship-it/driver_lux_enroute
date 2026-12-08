import 'package:dartz/dartz.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/change_password_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:driver_lux_enroute/features/settings/presentation/bloc/change_password/change_password_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/auth_test_harness.dart';

class _PasswordRepo extends RecordingAuthRepository {
  _PasswordRepo(this.result);

  final Either<Exception, String> result;
  final List<ChangePasswordParams> requests = [];

  @override
  Future<Either<Exception, String>> changePassword(
    ChangePasswordParams params,
  ) async {
    requests.add(params);
    return result;
  }
}

void main() {
  test('submit sends old/new password and succeeds with the message', () async {
    final repo = _PasswordRepo(const Right('Password changed'));
    final cubit = ChangePasswordCubit(authUseCase: AuthUseCase(repo));
    await cubit.submit(oldPassword: 'Secret#1', newPassword: 'Secret#2');
    expect(repo.requests.single.oldPassword, 'Secret#1');
    expect(repo.requests.single.newPassword, 'Secret#2');
    expect(cubit.state.apiStatus, ApiStatus.success);
    expect(cubit.state.successMessage, 'Password changed');
  });

  test('a failure shows its message', () async {
    final repo = _PasswordRepo(Left(Exception('Wrong password')));
    final cubit = ChangePasswordCubit(authUseCase: AuthUseCase(repo));
    await cubit.submit(oldPassword: 'bad', newPassword: 'Secret#2');
    expect(cubit.state.apiStatus, ApiStatus.error);
    expect(cubit.state.errorMessage, contains('Wrong password'));
  });
}
