import 'package:flutter/services.dart';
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
    this.centered = false,
    this.padded = true,
    this.safeTop = true,
    this.safeBottom = true,
    this.extendBody = false,
    this.background,
    this.overlayStyle,
    super.key,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;

  /// Pinned under the body, e.g. an [AppButton].
  final Widget? bottomAction;
  final Widget? bottomNavigationBar;

  /// Wraps [body] in a scroll view (forms, long content).
  final bool scrollable;

  /// Centres [body] vertically in the space left (e.g. a success screen).
  /// With [scrollable], it still scrolls when taller than the screen.
  final bool centered;

  /// Applies the screen padding to [body]: horizontal, plus a top gap below
  /// the app bar and a bottom gap ([AppSpacing.screenWithVertical]).
  final bool padded;

  /// Keeps [body] below the status bar. Off for a shell whose pages handle
  /// their own top inset (e.g. a header drawn behind the status bar).
  final bool safeTop;

  /// Keeps [body] above the bottom inset. Off for a screen whose scroll view
  /// pads by `context.bottomInset` itself, so content can scroll under a
  /// translucent bottom nav.
  final bool safeBottom;

  /// Draws [body] behind [bottomNavigationBar] (frosted floating nav).
  final bool extendBody;

  /// Drawn full screen behind [body], under the status and navigation bars
  /// (e.g. a background photo). [body] still keeps clear of the bars.
  final Widget? background;

  /// System bar icon style for this screen, e.g. [AppSystemUi.light] over a
  /// dark [background]. Null keeps the default ([AppSystemUi.dark]).
  final SystemUiOverlayStyle? overlayStyle;

  @override
  Widget build(BuildContext context) {
    Widget content = padded
        ? Padding(padding: AppSpacing.screenWithVertical, child: body)
        : body;
    if (centered) content = Center(child: content);
    if (scrollable) {
      final child = content;
      content = LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: centered
              ? ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: child,
                )
              : child,
        ),
      );
    }
    Widget safeBody = SafeArea(
      top: safeTop,
      bottom: safeBottom,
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
    );
    if (background case final background?) {
      safeBody = Stack(fit: StackFit.expand, children: [background, safeBody]);
    }
    final scaffold = Scaffold(
      extendBody: extendBody,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: safeBody,
    );
    return overlayStyle == null
        ? scaffold
        : AnnotatedRegion<SystemUiOverlayStyle>(
            value: overlayStyle!,
            child: scaffold,
          );
  }
}
