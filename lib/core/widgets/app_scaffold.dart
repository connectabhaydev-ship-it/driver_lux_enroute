import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';

/// Standard screen: optional [appBar], [body] with the screen padding, and an
/// optional [bottomAction] pinned at the bottom above the keyboard / home
/// indicator (design: Continue, Save Changes, Book Now …).
///
/// ```dart
/// AppScaffold(
///   appBar: AppAppBar(title: l10n.kChangePassword),
///   scrollable: true,
///   body: Column(children: [...]),
///   bottomAction: AppButton.primary(label: l10n.kSaveChanges, onPressed: _save),
/// )
/// ```
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    this.appBar,
    this.bottomAction,
    this.bottomNavigationBar,
    this.scrollable = false,
    this.padded = true,
    this.safeTop = true,
    super.key,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;

  /// Pinned under the body, e.g. an [AppButton].
  final Widget? bottomAction;
  final Widget? bottomNavigationBar;

  /// Wraps [body] in a scroll view (forms, long content).
  final bool scrollable;

  /// Applies the horizontal screen padding to [body].
  final bool padded;

  /// Keeps [body] below the status bar. Off for a shell whose pages handle
  /// their own top inset (e.g. a header drawn behind the status bar).
  final bool safeTop;

  @override
  Widget build(BuildContext context) {
    Widget content = padded
        ? Padding(padding: AppSpacing.screen, child: body)
        : body;
    if (scrollable) {
      content = SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: content,
      );
    }
    return Scaffold(
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: SafeArea(
        top: safeTop,
        child: Column(
          // Full width: a scrollable body must not shrink-wrap and centre.
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: content),
            if (bottomAction != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                ),
                child: bottomAction,
              ),
          ],
        ),
      ),
    );
  }
}
