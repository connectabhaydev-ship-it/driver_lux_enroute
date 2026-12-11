/// What a static page's URL points to (`docType` of `GET /api/webview`).
enum StaticPageDocType {
  url('url'),
  pdf('pdf');

  const StaticPageDocType(this.apiValue);

  final String apiValue;

  /// Anything but `pdf` is loaded as a normal web page.
  static StaticPageDocType fromApi(String? value) =>
      value?.trim().toLowerCase() == pdf.apiValue ? pdf : url;

  bool get isPdf => this == StaticPageDocType.pdf;
}
