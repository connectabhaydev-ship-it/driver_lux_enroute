part of 'delete_account_cubit.dart';

@immutable
class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  final ApiStatus apiStatus;
  final String? errorMessage;

  /// The server's readable message; empty when it sent only "Success".
  final String? successMessage;

  @override
  List<Object?> get props => [apiStatus, errorMessage, successMessage];
}
