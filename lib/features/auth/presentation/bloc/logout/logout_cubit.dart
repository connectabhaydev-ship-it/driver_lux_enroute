import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/network.dart';
import '../../../domain/use_cases/auth_use_case.dart';

// cache: off — one-off action, nothing to persist
class LogoutCubit extends Cubit<ApiStatus> {
  LogoutCubit({required this._authUseCase}) : super(ApiStatus.initial);

  final AuthUseCase _authUseCase;

  /// Clears the session; the router then shows Welcome.
  Future<void> logout() async {
    if (state.isLoading) return;
    emit(ApiStatus.loading);
    await _authUseCase.logout();
    // The redirect may have closed the screen (and this cubit) already.
    if (!isClosed) emit(ApiStatus.success);
  }
}
