/// The permissions a driver needs to work: location and notifications.
/// Resolve with `getIt<BaseDriverPermissionService>()`.
abstract interface class BaseDriverPermissionService {
  /// Asks for both, one after another so dialogs never stack; the driver may
  /// refuse. Called when the dashboard opens. Never throws.
  Future<void> requestAll();

  /// Completes when no [requestAll] is open (at once when none is). Wait for
  /// it before opening a screen on its own: a page pushed over the open
  /// dialogs hides them.
  Future<void> get settled;

  /// For the ride steps that can't go on without them: explains what is
  /// missing and asks (system prompt, then the app settings) until both are
  /// on. False when the driver closes the dialog: the step must not be sent.
  Future<bool> ensureForRide();
}
