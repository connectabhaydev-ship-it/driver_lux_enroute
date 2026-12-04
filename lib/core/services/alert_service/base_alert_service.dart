import 'package:flutter/widgets.dart';

/// Transient user messages (toasts / snackbars). Use through
/// `getIt<BaseAlertService>()` so the implementation can be swapped.
abstract class BaseAlertService {
  void showAlert(String message, {String? title});

  void showErrorMessage(
    String message, {
    Duration? duration,
    DismissDirection? dismissDirection,
  });

  void showSuccessMessage(
    String message, {
    Duration? duration,
    DismissDirection? dismissDirection,
  });
}
