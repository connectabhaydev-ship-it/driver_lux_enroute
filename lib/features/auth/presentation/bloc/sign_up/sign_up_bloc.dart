import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../domain/entities/sign_up_param.dart';
import '../../../domain/use_cases/auth_use_case.dart';

part 'sign_up_event.dart';
part 'sign_up_state.dart';

// cache: off — auth flow with credentials, never persisted
class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc({required this._authUseCase}) : super(const SignUpState()) {
    on<SignUpSubmitted>(_onSubmitted);
  }

  final AuthUseCase _authUseCase;

  Future<void> _onSubmitted(
    SignUpSubmitted event,
    Emitter<SignUpState> emit,
  ) async {
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    // Checks the email and mobile are free, then texts the code.
    final result = await _authUseCase.requestSignUpOtp(event.params);
    result.fold(
      (e) => _fail(e, emit),
      (message) =>
          emit(state.copyWith(apiStatus: ApiStatus.success, message: message)),
    );
  }

  /// A cancelled request is not an error; anything else shows its message.
  void _fail(Exception e, Emitter<SignUpState> emit) {
    if (e is RequestCancelledException) {
      emit(state.copyWith(apiStatus: ApiStatus.initial));
      return;
    }
    emit(
      state.copyWith(apiStatus: ApiStatus.error, errorMessage: e.toString()),
    );
  }
}
