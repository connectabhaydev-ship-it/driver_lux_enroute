import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_loading_overlay.dart';

/// Shows [AppLoadingOverlay] while [isLoading] is true for the state of bloc
/// [B], and hides it when it turns false (or when this widget is disposed).
///
/// ```dart
/// AppLoadingOverlayListener<LogoutCubit, ApiStatus>(
///   isLoading: (status) => status.isLoading,
///   child: ...,
/// )
/// ```
class AppLoadingOverlayListener<B extends StateStreamable<S>, S>
    extends StatefulWidget {
  const AppLoadingOverlayListener({
    required this.isLoading,
    required this.child,
    this.message,
    super.key,
  });

  final bool Function(S state) isLoading;
  final Widget child;

  /// Optional text under the spinner.
  final String? message;

  @override
  State<AppLoadingOverlayListener<B, S>> createState() =>
      _AppLoadingOverlayListenerState<B, S>();
}

class _AppLoadingOverlayListenerState<B extends StateStreamable<S>, S>
    extends State<AppLoadingOverlayListener<B, S>> {
  VoidCallback? _hide;

  void _sync(bool loading) {
    if (loading && _hide == null) {
      _hide = AppLoadingOverlay.show(context, message: widget.message);
    } else if (!loading) {
      _hide?.call();
      _hide = null;
    }
  }

  @override
  void dispose() {
    _hide?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<B, S>(
    listenWhen: (previous, current) =>
        widget.isLoading(previous) != widget.isLoading(current),
    listener: (_, state) => _sync(widget.isLoading(state)),
    child: widget.child,
  );
}
