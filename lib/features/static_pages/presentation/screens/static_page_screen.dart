import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/static_page_cubit.dart';
import '../bloc/static_page_state.dart';

/// A backend static page (Terms, Privacy …): gets its URL, then shows it in
/// [AppWebViewScreen]. Same keys as the web page, as it is one screen to the
/// user.
class StaticPageScreen extends StatelessWidget {
  const StaticPageScreen({required this.page, super.key});

  final StaticPage page;

  static const String routeName = '/static-page';

  @override
  Widget build(BuildContext context) {
    final title = page.title(context.l10n);
    return BlocBuilder<StaticPageCubit, StaticPageState>(
      // With a page on screen, only a new URL matters.
      buildWhen: (previous, current) =>
          previous.page != current.page || current.page == null,
      builder: (context, state) {
        final found = state.page;
        if (found != null) {
          return AppWebViewScreen(
            // A new URL (or type) starts a new WebView.
            key: ValueKey((found.url, found.docType)),
            args: WebPageArgs(
              title: title,
              url: found.url,
              isPdf: found.docType.isPdf,
            ),
          );
        }
        return AppScaffold(
          key: CommonWidgetKeys.webPagePage,
          appBar: AppAppBar(title: title),
          padded: false,
          body: state.apiStatus == ApiStatus.error
              ? WebPageError(onRetry: context.read<StaticPageCubit>().load)
              : const AppLoadingIndicator.page(),
        );
      },
    );
  }
}
