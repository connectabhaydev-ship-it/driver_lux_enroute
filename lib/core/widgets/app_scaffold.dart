import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';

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
    this.overlayStyle = AppSystemUi.dark,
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

  /// Keeps [body] above the bottom inset. Off for a dashboard tab, whose
  /// content scrolls behind the frosted nav bar and the floating ride card: a
  /// [scrollable] body then ends with that inset, any other pads its own list
  /// (`context.bottomInset`).
  final bool safeBottom;

  /// Draws [body] behind [bottomNavigationBar] (frosted floating nav).
  final bool extendBody;

  /// Drawn full screen behind [body], under the status and navigation bars
  /// (e.g. a background photo). [body] still keeps clear of the bars.
  final Widget? background;

  /// System bar icon style for this screen, e.g. [AppSystemUi.light] over a
  /// dark [background]. Always declared, so a screen without its own style
  /// resets the bars instead of keeping the last screen's (e.g. light icons
  /// after a dark screen is popped). A header region inside the body (a dark
  /// profile header) still wins.
  final SystemUiOverlayStyle overlayStyle;

  /// Space under a form while the keyboard is up: [AppSpacing.keyboardGap] in
  /// all. It follows the keyboard's height, so the form comes down evenly with
  /// it; a gap that switches off at the end makes the form stall, then snap.
  static double _keyboardGap(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final safeArea = MediaQuery.viewPaddingOf(context).bottom;
    // The keyboard covers the home indicator, which drops that inset from the
    // scroll view's own padding; give it back so the total stays steady.
    final coveredInset = math.min(safeArea, keyboard);
    final progress = math.min(keyboard / AppSizes.keyboardGapFullAt, 1.0);
    return coveredInset +
        math.max(AppSpacing.keyboardGap - safeArea, AppSpacing.none) * progress;
  }

  @override
  Widget build(BuildContext context) {
    Widget content = padded
        ? Padding(padding: AppSpacing.screenWithVertical, child: body)
        : body;
    if (centered) content = Center(child: content);
    if (scrollable) {
      final child = content;
      // Room for the last field to scroll clear of the keyboard; a
      // [bottomAction] already keeps the body above it. Never null: that would
      // rebuild the form and drop its focus. Read here, not in the
      // LayoutBuilder: the Scaffold hides the keyboard inset from its body.
      final keyboardPadding = bottomAction == null
          ? EdgeInsets.only(bottom: _keyboardGap(context))
          : EdgeInsets.zero;
      content = LayoutBuilder(
        builder: (context, constraints) {
          // Read here: with [extendBody] it includes the bottom nav's height.
          // The scroll view pads the inset itself, so content scrolls behind
          // the home indicator instead of stopping above an empty band. A
          // [bottomAction] already sits above the inset.
          final inset = EdgeInsets.only(
            bottom: safeBottom && bottomAction != null
                ? AppSpacing.none
                : context.bottomInset,
          );
          return SingleChildScrollView(
            padding: keyboardPadding + inset,
            child: centered
                ? ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.deflate(inset).maxHeight,
                    ),
                    child: child,
                  )
                : child,
          );
        },
      );
    }
    Widget safeBody = SafeArea(
      top: safeTop,
      // A scrollable body and a bottom action handle the inset themselves.
      bottom: safeBottom && !scrollable && bottomAction == null,
      child: Column(
        // Full width: a scrollable body must not shrink-wrap and centre.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: content),
          if (bottomAction != null)
            SafeArea(
              top: false,
              bottom: safeBottom,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                ),
                child: bottomAction,
              ),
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: scaffold,
    );
  }
}
