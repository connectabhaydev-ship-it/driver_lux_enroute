import 'package:material_ui/material_ui.dart';

import '../../extensions/extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../app_empty_state.dart';
import '../buttons/app_button.dart';

/// "Couldn't load this page", with Retry when [onRetry] is given.
class WebPageError extends StatelessWidget {
  const WebPageError({this.onRetry, super.key});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => AppEmptyState(
    key: CommonWidgetKeys.webPageErrorState,
    title: context.l10n.kPageLoadFailed,
    message: context.l10n.kSomethingWentWrong,
    action: onRetry == null
        ? null
        : AppButton.primary(
            key: CommonWidgetKeys.webPageRetryButton,
            label: context.l10n.kRetry,
            onPressed: onRetry,
          ),
  );
}
