/// Whether a tapped notification's screen can be opened right now.
enum NotificationNavigationReadiness {
  /// Open it now.
  ready,

  /// The app is still starting (no router yet, splash screen): keep it and
  /// try again when the location changes.
  wait,

  /// It can't be opened (signed out): drop it.
  drop,
}
