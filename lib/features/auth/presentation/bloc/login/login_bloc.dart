import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../domain/entities/login_param.dart';
import '../../../domain/use_cases/auth_use_case.dart';

part 'login_event.dart';
part 'login_state.dart';

// cache: off — auth flow with credentials, never persisted
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required this._authUseCase}) : super(const LoginState()) {
    on<LoginSubmitted>(_onSubmitted);
  }

  final AuthUseCase _authUseCase;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final result = await _authUseCase.login(
      LoginParams(email: event.email, password: event.password),
    );
    result.fold(
      (e) => _fail(e, emit),
      (_) => emit(state.copyWith(apiStatus: ApiStatus.success)),
    );
  }

  /// A cancelled request is not an error; anything else shows its message.
  void _fail(Exception e, Emitter<LoginState> emit) {
    if (e is RequestCancelledException) {
      emit(state.copyWith(apiStatus: ApiStatus.initial));
      return;
    }
    emit(
      state.copyWith(apiStatus: ApiStatus.error, errorMessage: e.toString()),
    );
  }
}
