/// Load state of the in-app web page (`AppWebViewScreen`).
enum WebPageStatus {
  loading,
  loaded,
  failed;

  bool get isLoading => this == WebPageStatus.loading;
  bool get isFailed => this == WebPageStatus.failed;
}
