/// Sort direction of a list API (`sortOrder`).
enum SortOrder {
  /// Newest / largest first.
  desc,

  /// Oldest / smallest first.
  asc;

  /// The API value (`sortOrder` query parameter).
  String get apiKey => name;
}
