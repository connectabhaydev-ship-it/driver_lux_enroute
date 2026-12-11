import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
// The test seam of webview_flutter (its own transitive package).
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

const _url = 'https://api.test/page';

/// Stands in for the native WebView; the test fires the page events.
class _FakePlatform extends WebViewPlatform {
  late _FakeDelegate delegate;
  final List<Uri> loads = [];

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => _FakeController(params, this);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => delegate = _FakeDelegate(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _FakeWidget(params);
}

class _FakeController extends PlatformWebViewController {
  _FakeController(super.params, this.platform) : super.implementation();

  final _FakePlatform platform;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}

  @override
  Future<void> loadRequest(LoadRequestParams params) async =>
      platform.loads.add(params.uri);
}

class _FakeDelegate extends PlatformNavigationDelegate {
  _FakeDelegate(super.params) : super.implementation();

  late PageEventCallback finished;
  late HttpResponseErrorCallback httpError;
  late WebResourceErrorCallback resourceError;

  @override
  Future<void> setOnNavigationRequest(NavigationRequestCallback _) async {}

  @override
  Future<void> setOnPageStarted(PageEventCallback _) async {}

  @override
  Future<void> setOnPageFinished(PageEventCallback callback) async =>
      finished = callback;

  @override
  Future<void> setOnHttpError(HttpResponseErrorCallback callback) async =>
      httpError = callback;

  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback callback) async =>
      resourceError = callback;
}

class _FakeWidget extends PlatformWebViewWidget {
  _FakeWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

HttpResponseError _httpError(String? url) => HttpResponseError(
  request: url == null ? null : WebResourceRequest(uri: Uri.parse(url)),
  response: const WebResourceResponse(uri: null, statusCode: 400),
);

void main() {
  late _FakePlatform platform;

  setUp(() => WebViewPlatform.instance = platform = _FakePlatform());

  Future<void> open(WidgetTester tester, {bool isPdf = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AppWebViewScreen(
          args: WebPageArgs(title: 'Terms', url: _url, isPdf: isPdf),
        ),
      ),
    );
    await tester.pump();
  }

  final error = find.byKey(CommonWidgetKeys.webPageErrorState);
  final loader = find.byType(AppLoadingIndicator);

  testWidgets('a PDF opens in the web viewer on Android', (tester) async {
    await open(tester, isPdf: true);
    expect(platform.loads.single.host, 'docs.google.com');
    expect(platform.loads.single.queryParameters['url'], _url);
  });

  testWidgets('a PDF loads directly on iOS', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await open(tester, isPdf: true);
    debugDefaultTargetPlatformOverride = null;
    expect(platform.loads.single.toString(), _url);
  });

  testWidgets('a PDF iOS refuses (Lockdown Mode) opens in the web viewer', (
    tester,
  ) async {
    const refused = WebResourceError(
      errorCode: 102,
      description: 'Frame load interrupted',
      isForMainFrame: true,
    );
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await open(tester, isPdf: true);
    platform.delegate.resourceError(refused);
    await tester.pump();
    debugDefaultTargetPlatformOverride = null;
    expect(platform.loads, hasLength(2));
    expect(platform.loads.last.host, 'docs.google.com');
    expect(platform.loads.last.queryParameters['url'], _url);
    expect(error, findsNothing);

    // Refused there too: the error shows, with no reload loop.
    platform.delegate.resourceError(refused);
    await tester.pump();
    expect(platform.loads, hasLength(2));
    expect(error, findsOneWidget);
  });

  testWidgets('shows the loader until the page finishes', (tester) async {
    await open(tester);
    expect(find.byKey(CommonWidgetKeys.webPageView), findsOneWidget);
    expect(loader, findsOneWidget);

    platform.delegate.finished(_url);
    await tester.pump();
    expect(loader, findsNothing);
    expect(error, findsNothing);
  });

  testWidgets('a page with an HTTP error shows the error, Retry reloads', (
    tester,
  ) async {
    await open(tester);
    platform.delegate
      ..httpError(_httpError(_url))
      ..finished(_url);
    await tester.pump();
    expect(error, findsOneWidget);

    await tester.tap(find.byKey(CommonWidgetKeys.webPageRetryButton));
    await tester.pump();
    expect(platform.loads, hasLength(2));
    expect(error, findsNothing);

    platform.delegate.finished(_url);
    await tester.pump();
    expect(error, findsNothing);
    expect(loader, findsNothing);
  });

  testWidgets('an HTTP error without a request (iOS) is the page', (
    tester,
  ) async {
    await open(tester);
    platform.delegate
      ..httpError(_httpError(null))
      ..finished(_url);
    await tester.pump();
    expect(error, findsOneWidget);
  });

  testWidgets('a missing image or a cancelled load keeps the page', (
    tester,
  ) async {
    await open(tester);
    platform.delegate
      ..httpError(_httpError('https://api.test/favicon.ico'))
      ..resourceError(
        const WebResourceError(
          errorCode: -999,
          description: 'cancelled',
          isForMainFrame: true,
        ),
      )
      ..finished(_url);
    await tester.pump();
    expect(error, findsNothing);
  });

  testWidgets('events after the screen closed are ignored', (tester) async {
    await open(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    platform.delegate
      ..httpError(_httpError(null))
      ..finished(_url);
    expect(tester.takeException(), isNull);
  });
}
