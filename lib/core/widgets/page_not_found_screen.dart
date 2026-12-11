import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../generated/assets.gen.dart';
import '../extensions/context_extensions.dart';
import '../widget_keys/widget_keys.dart';
import 'app_empty_state.dart';
import 'app_scaffold.dart';
import 'buttons/app_button.dart';
import 'universal_image.dart';

/// Fallback for a location the app has no route for (a bad link or an
/// outdated notification). Its button and the system back return to the previous
/// screen, or open [homeLocation] when there is none: "Back to Home", or
/// "Back to login" when not [signedIn].
class PageNotFoundScreen extends StatelessWidget {
  const PageNotFoundScreen({
    required this.homeLocation,
    required this.signedIn,
    super.key,
  });

  final String homeLocation;
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canPop = context.canPop();
    final page = AppScaffold(
      key: CommonWidgetKeys.pageNotFoundPage,
      padded: false,
      body: AppEmptyState(
        image: UniversalImage(
          path: Assets.svgs.pageNotFound.path,
          color: context.colors.primary,
        ),
        title: l10n.kPageNotFound,
        message: l10n.kPageNotFoundMessage,
        action: AppButton.primary(
          key: CommonWidgetKeys.pageNotFoundBackButton,
          label: canPop
              ? l10n.kGoBack
              : signedIn
              ? l10n.kBackToHome
              : l10n.kBackToLogin,
          onPressed: () => canPop ? context.pop() : context.go(homeLocation),
        ),
      ),
    );
    if (canPop) return page;
    // With no screen below, go_router's own system back handling throws.
    return BackButtonListener(
      onBackButtonPressed: () async {
        context.go(homeLocation);
        return true;
      },
      child: page,
    );
  }
}
