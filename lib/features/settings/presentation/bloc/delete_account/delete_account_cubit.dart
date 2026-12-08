import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../../auth/domain/use_cases/auth_use_case.dart';

part 'delete_account_state.dart';

/// Settings → Delete Account: `PUT /api/driver/delete/my/account`.
// cache: off — one-off destructive action, nothing to persist
class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit({required this._authUseCase})
    : super(const DeleteAccountState());

  final AuthUseCase _authUseCase;

  /// On success the session is cleared; the router then shows Welcome.
  Future<void> deleteAccount() async {
    if (state.apiStatus.isLoading) return;
    // Clears old messages so a repeated one still toasts.
    emit(const DeleteAccountState(apiStatus: ApiStatus.loading));
    final result = await _authUseCase.deleteAccount();
    if (isClosed) return;
    result.fold(
      (e) => emit(
        // A cancelled request is not an error.
        e is RequestCancelledException
            ? const DeleteAccountState()
            : DeleteAccountState(
                apiStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
      ),
      (message) => emit(
        DeleteAccountState(
          apiStatus: ApiStatus.success,
          successMessage: message,
        ),
      ),
    );
  }
}
