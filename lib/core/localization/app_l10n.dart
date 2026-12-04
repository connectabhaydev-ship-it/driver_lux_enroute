import '../../injection_container.dart';
import '../services/navigation_service/navigation_service.dart';
import 'app_locale.dart';
import 'l10n/app_localizations.dart';

/// Strings for code that has no [BuildContext] (validators, network layer,
/// services). Uses the navigator's context when the app is mounted, otherwise
/// the fallback locale. In widgets prefer `context.l10n`.
AppLocalizations get appL10n {
  final context = getIt.isRegistered<BaseNavigationService>()
      ? getIt<BaseNavigationService>().navigatorStateKey.currentContext
      : null;
  return context != null
      ? AppLocalizations.of(context)
      : lookupAppLocalizations(AppLocale.fallbackLocale);
}
