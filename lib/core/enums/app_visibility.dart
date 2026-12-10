/// Whether the app is on screen (`foreground`) or not (`background`): sent
/// with each location fix (`appState`), since phones slow location down in
/// the background.
enum AppVisibility {
  foreground,
  background;

  /// The API value.
  String get apiValue => name;
}
