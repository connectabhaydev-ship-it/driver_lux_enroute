import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../injection_container.dart';
import '../../enums/enums.dart';
import '../../extensions/extensions.dart';
import '../../network/constants/document_viewer_endpoints.dart';
import '../../services/logger_service/app_logger.dart';
import '../../utils/url_launcher_utils.dart';
import '../../widget_keys/widget_keys.dart';
import '../app_bars/app_bars.dart';
import '../app_loading_indicator.dart';
import '../app_scaffold.dart';
import 'web_page_args.dart';
import 'web_page_error.dart';

/// In-app web page (static pages such as Terms and Privacy). Loads http(s)
/// only; other links (`mailto:`, `tel:` …) open outside the app. Back goes
/// back inside the page first, then closes the screen. An HTTP error (e.g. a
/// page the backend doesn't have) shows the error state, not the raw response.
class AppWebViewScreen extends StatefulWidget {
  const AppWebViewScreen({required this.args, super.key});

  final WebPageArgs args;

  static const String routeName = '/web-page';

  @override
  State<AppWebViewScreen> createState() => _AppWebViewScreenState();
}

class _AppWebViewScreenState extends State<AppWebViewScreen> {
  static const String _tag = 'WebView';

  /// iOS `NSURLErrorCancelled`: a newer navigation replaced this one.
  static const int _cancelledError = -999;

  /// iOS WebKit "frame load interrupted": it refused to show the file, as
  /// Lockdown Mode does for every PDF.
  static const int _loadInterruptedError = 102;

  /// URLs that answered with an HTTP error since the last [_load]. Android
  /// reports images and scripts too, so the page is judged once it finishes.
  final Set<String> _httpErrorUrls = {};

  /// Moves to the web viewer when iOS refuses a PDF ([_openInViewer]).
  late Uri? _uri = _pageUri(widget.args);

  /// Null when the URL isn't a web page; the screen then shows the error.
  late final WebViewController? _controller = _uri == null
      ? null
      : _createController();

  late final ValueNotifier<WebPageStatus> _status = ValueNotifier(
    _uri == null ? WebPageStatus.failed : WebPageStatus.loading,
  );

  @override
  void initState() {
    super.initState();
    if (_uri == null) {
      AppLogger.warning('Not a web page URL', tag: _tag);
    } else {
      _load();
    }
  }

  @override
  void dispose() {
    _status.dispose();
    super.dispose();
  }

  static Uri? _pageUri(WebPageArgs args) {
    final uri = _webUri(args.url);
    final needsViewer =
        args.isPdf && defaultTargetPlatform == TargetPlatform.android;
    return uri != null && needsViewer ? DocumentViewerEndpoints.pdf(uri) : uri;
  }

  static Uri? _webUri(String url) {
    final uri = Uri.tryParse(url.trim());
    final isWeb =
        uri != null && (uri.isScheme('https') || uri.isScheme('http'));
    return isWeb && uri.host.isNotEmpty ? uri : null;
  }

  WebViewController _createController() => WebViewController()
    // Hosted pages (docs, help centres) may render with JavaScript; no
    // channels are exposed to them.
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: _onNavigationRequest,
        onPageStarted: (_) {
          if (!mounted || _status.value.isFailed) return;
          _status.value = WebPageStatus.loading;
        },
        onPageFinished: (url) {
          if (!mounted || !_status.value.isLoading) return;
          _status.value = _httpErrorUrls.contains(url)
              ? WebPageStatus.failed
              : WebPageStatus.loaded;
        },
        onHttpError: (error) {
          if (!mounted) return;
          AppLogger.warning('HTTP ${error.response?.statusCode}', tag: _tag);
          final url = error.request?.uri;
          if (url != null) {
            _httpErrorUrls.add(url.toString());
          } else {
            // iOS sends no request: it only reports page navigations.
            _status.value = WebPageStatus.failed;
          }
        },
        onWebResourceError: (error) {
          if (!mounted || error.errorCode == _cancelledError) return;
          // A failed image or script must not replace the whole page.
          if (!(error.isForMainFrame ?? true)) return;
          AppLogger.warning(
            'Page failed to load: ${error.errorType} ${error.errorCode}',
            tag: _tag,
          );
          if (error.errorCode == _loadInterruptedError && _openInViewer()) {
            return;
          }
          _status.value = WebPageStatus.failed;
        },
      ),
    );

  /// Loads a PDF the WebView refused in the web viewer. False when the page
  /// isn't a PDF or is already there.
  bool _openInViewer() {
    final uri = _webUri(widget.args.url);
    if (!widget.args.isPdf || uri == null) return false;
    final viewer = DocumentViewerEndpoints.pdf(uri);
    if (_uri == viewer) return false;
    _uri = viewer;
    _load();
    return true;
  }

  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);
    if (uri == null || uri.isScheme('https') || uri.isScheme('http')) {
      return NavigationDecision.navigate;
    }
    unawaited(_openExternally(request.url));
    return NavigationDecision.prevent;
  }

  Future<void> _openExternally(String url) async {
    if (!mounted) return;
    final message = context.l10n.kCouldNotOpenLink;
    if (!await UrlLauncherUtils.open(url)) {
      alertService.showErrorMessage(message);
    }
  }

  void _load() {
    final controller = _controller;
    final uri = _uri;
    if (controller == null || uri == null) return;
    _httpErrorUrls.clear();
    _status.value = WebPageStatus.loading;
    unawaited(controller.loadRequest(uri));
  }

  /// Back inside the page while it has history, else close the screen.
  Future<void> _onBack() async {
    final controller = _controller;
    if (controller != null &&
        !_status.value.isFailed &&
        await controller.canGoBack()) {
      await controller.goBack();
      return;
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_onBack());
      },
      child: AppScaffold(
        key: CommonWidgetKeys.webPagePage,
        appBar: AppAppBar(title: widget.args.title),
        padded: false,
        // The page runs behind the transparent system navigation bar.
        safeBottom: false,
        body: ValueListenableBuilder<WebPageStatus>(
          valueListenable: _status,
          // The WebView stays mounted; the loader and the error sit on top.
          builder: (context, status, webView) => Stack(
            fit: StackFit.expand,
            children: [
              ?webView,
              if (status.isLoading) const AppLoadingIndicator.page(),
              if (status.isFailed)
                ColoredBox(
                  color: context.colors.surface,
                  child: WebPageError(
                    onRetry: controller == null ? null : _load,
                  ),
                ),
            ],
          ),
          child: controller == null
              ? null
              : WebViewWidget(
                  key: CommonWidgetKeys.webPageView,
                  controller: controller,
                ),
        ),
      ),
    );
  }
}
