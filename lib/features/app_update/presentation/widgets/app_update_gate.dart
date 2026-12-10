import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/env/environment_config.dart';
import '../../../../core/localization/localization.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/app_info_service/base_app_info_service.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/dialogs/update_available_dialog.dart';
import '../../../../injection_container.dart';
import '../../../splash/presentation/screens/splash_screen.dart';
import '../bloc/app_update_cubit.dart';
import '../bloc/app_update_state.dart';

/// Runs the launch version check and shows [UpdateAvailableDialog] when the
/// server asks for an update: dismissible for an optional one, blocking
/// (shown again after every store visit) for a forced one.
///
/// Placed once around the router's content (`App`), so both apps share it.
/// The dialog waits until the app leaves the splash screen.
class AppUpdateGate extends StatefulWidget {
  const AppUpdateGate({required this.router, required this.child, super.key});

  final GoRouter router;
  final Widget child;

  @override
  State<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends State<AppUpdateGate> {
  late final AppUpdateCubit _cubit = getIt<AppUpdateCubit>();

  /// The update waiting for the app to leave the splash screen.
  AppUpdateState? _pending;
  bool _showing = false;

  static const _tag = 'AppUpdate';

  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_showPending);
    unawaited(_cubit.check());
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_showPending);
    unawaited(_cubit.close());
    super.dispose();
  }

  void _onUpdate(BuildContext _, AppUpdateState state) {
    _pending = state;
    _showPending();
  }

  void _showPending() {
    final update = _pending;
    final navigatorContext =
        widget.router.routerDelegate.navigatorKey.currentContext;
    if (update == null || _showing || navigatorContext == null) return;
    final config = widget.router.routerDelegate.currentConfiguration;
    if (config.isEmpty || config.uri.path == SplashScreen.routeName) return;
    _pending = null;
    unawaited(_prompt(navigatorContext, update));
  }

  Future<void> _prompt(BuildContext context, AppUpdateState update) async {
    _showing = true;
    try {
      if (update.type.isForce) {
        // Blocking: comes back after every store visit until updated.
        while (context.mounted) {
          await UpdateAvailableDialog.show(
            context,
            message: update.message,
            force: true,
            onUpdate: _openStore,
          );
        }
      } else if (await UpdateAvailableDialog.show(
        context,
        message: update.message,
      )) {
        await _openStore();
      }
    } finally {
      _showing = false;
    }
  }

  /// Opens this app's store listing; toasts when it can't.
  Future<void> _openStore() async {
    final url = _storeUrl();
    if (url != null && await UrlLauncherUtils.open(url)) return;
    alertService.showErrorMessage(appL10n.kCouldNotOpenLink);
  }

  String? _storeUrl() {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return StoreEndpoints.playStore(getIt<BaseAppInfoService>().packageName);
    }
    final appStoreId = EnvironmentConfig.instance.appStoreId;
    if (appStoreId.isNotEmpty) return StoreEndpoints.appStore(appStoreId);
    AppLogger.warning('APP_STORE_ID is empty: no store link', tag: _tag);
    return null;
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<AppUpdateCubit, AppUpdateState>(
        bloc: _cubit,
        listenWhen: (_, state) => state.type.hasUpdate,
        listener: _onUpdate,
        child: widget.child,
      );
}
