import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../extensions/widget_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../buttons/app_button.dart';
import '../buttons/app_circle_button.dart';
import '../pressable_container.dart';

/// Colour family of the dialog's icon badge and main button.
enum AppDialogTone {
  /// Red badge + red button: cancel ride, logout.
  destructive,

  /// Gray badge + black button: delete account, neutral confirmations.
  neutral,

  /// Yellow badge + black button: card actions.
  accent,
}

/// Which button closed a [AppDialog.choose] dialog.
enum AppDialogResult {
  /// The main (filled) button.
  confirm,

  /// The second (outlined) button.
  secondary,
}

/// The app's confirmation dialog (design: Cancel Ride, Delete Account, Logout):
/// close ✕ top-right, icon badge, title, message, main button and an optional
/// red text action.
///
/// ```dart
/// final confirmed = await AppDialog.show(
///   context,
///   icon: Assets.svgs.cross.svg(),
///   title: l10n.kCancelRide,
///   message: l10n.kCancelRideMessage,
///   confirmLabel: l10n.kYesCancel,
/// );
/// if (confirmed) bloc.add(const CancelRide());
/// ```
/// Returns `true` for the main action, `false` for cancel, close or tapping
/// outside. Outside a widget, use `getIt<BaseDialogService>().confirm(...)`.
///
/// Pass [onConfirm] to run the action inside the dialog: the main button
/// shows a spinner (close, cancel and back are blocked) until it completes,
/// then the dialog closes and `true` is returned.
///
/// Two choices (e.g. camera / gallery): [AppDialog.choose] adds a second
/// button and returns the [AppDialogResult], or null when dismissed.
class AppDialog extends StatefulWidget {
  const AppDialog({
    required this.title,
    required this.confirmLabel,
    this.icon,
    this.illustration,
    this.message,
    this.secondaryLabel,
    this.cancelLabel,
    this.tone = AppDialogTone.destructive,
    this.ringedIcon = true,
    this.confirmKey = CommonWidgetKeys.dialogConfirmButton,
    this.secondaryKey = CommonWidgetKeys.dialogSecondaryButton,
    this.cancelKey = CommonWidgetKeys.dialogCancelButton,
    this.onConfirm,
    this.dismissible = true,
    super.key,
  });

  /// A provided asset widget, tinted to the tone. No badge when null.
  final Widget? icon;

  /// Full-colour artwork shown as-is above the title (no badge). Wins over
  /// [icon] when both are set.
  final Widget? illustration;
  final String title;
  final String? message;
  final String confirmLabel;

  /// Optional second button under the main one ([AppDialogResult.secondary]).
  final String? secondaryLabel;

  /// Optional text action under the button ("Cancel"): red, or the accent
  /// colour for [AppDialogTone.accent] ("Update Later").
  final String? cancelLabel;
  final AppDialogTone tone;

  /// Inner ring around the icon (Cancel Ride, Delete Account) or a single
  /// circle (Logout).
  final bool ringedIcon;

  /// Appium keys of the two buttons; callers with their own keys pass them.
  final Key confirmKey;
  final Key secondaryKey;
  final Key cancelKey;

  /// Action run by the main button while it shows a spinner; the dialog
  /// closes with [AppDialogResult.confirm] when it completes. When null the
  /// dialog closes right away.
  final Future<void> Function()? onConfirm;

  /// False for a blocking dialog (forced update): no close ✕, and back or
  /// tapping outside doesn't close it; only the main button does.
  final bool dismissible;

  static Future<bool> show(
    BuildContext context, {
    Widget? icon,
    Widget? illustration,
    required String title,
    required String message,
    required String confirmLabel,
    String? cancelLabel,
    AppDialogTone tone = AppDialogTone.destructive,
    bool ringedIcon = true,
    Key? key,
    Key confirmKey = CommonWidgetKeys.dialogConfirmButton,
    Key cancelKey = CommonWidgetKeys.dialogCancelButton,
    Future<void> Function()? onConfirm,
    bool dismissible = true,
  }) async {
    final result = await showDialog<AppDialogResult>(
      context: context,
      barrierDismissible: dismissible,
      builder: (_) => AppDialog(
        key: key,
        icon: icon,
        illustration: illustration,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        tone: tone,
        ringedIcon: ringedIcon,
        confirmKey: confirmKey,
        cancelKey: cancelKey,
        onConfirm: onConfirm,
        dismissible: dismissible,
      ),
    );
    return result == AppDialogResult.confirm;
  }

  /// Shows the dialog with two buttons; returns the one tapped, or null for
  /// close, cancel or tapping outside. [key] goes on the dialog root.
  /// [onConfirm] runs inside the dialog as in [show] (spinner on the main
  /// button, other actions blocked).
  static Future<AppDialogResult?> choose(
    BuildContext context, {
    required String title,
    required String confirmLabel,
    required String secondaryLabel,
    Widget? icon,
    String? message,
    AppDialogTone tone = AppDialogTone.neutral,
    bool ringedIcon = true,
    Key confirmKey = CommonWidgetKeys.dialogConfirmButton,
    Key secondaryKey = CommonWidgetKeys.dialogSecondaryButton,
    Key? key,
    Future<void> Function()? onConfirm,
  }) => showDialog<AppDialogResult>(
    context: context,
    builder: (_) => AppDialog(
      key: key,
      icon: icon,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      secondaryLabel: secondaryLabel,
      tone: tone,
      ringedIcon: ringedIcon,
      confirmKey: confirmKey,
      secondaryKey: secondaryKey,
      onConfirm: onConfirm,
    ),
  );

  @override
  State<AppDialog> createState() => _AppDialogState();
}

class _AppDialogState extends State<AppDialog> {
  /// True while [AppDialog.onConfirm] runs.
  final ValueNotifier<bool> _busy = ValueNotifier(false);

  @override
  void dispose() {
    _busy.dispose();
    super.dispose();
  }

  void _close([AppDialogResult? result]) {
    if (_busy.value) return;
    if (!widget.dismissible && result != AppDialogResult.confirm) return;
    Navigator.of(context).pop(result);
  }

  Future<void> _confirm() async {
    final action = widget.onConfirm;
    if (action == null) return _close(AppDialogResult.confirm);
    if (_busy.value) return;
    _busy.value = true;
    try {
      await action();
    } finally {
      if (mounted) {
        _busy.value = false;
        _close(AppDialogResult.confirm);
      }
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: _busy,
    builder: (context, busy, _) => PopScope(
      canPop: !busy && widget.dismissible,
      child: _buildFrame(context, busy),
    ),
  );

  Widget _buildFrame(BuildContext context, bool busy) {
    final colors = context.colors;
    final AppDialog(
      :icon,
      :illustration,
      :title,
      :message,
      :confirmLabel,
      :secondaryLabel,
      :cancelLabel,
      :tone,
      :ringedIcon,
      :confirmKey,
      :secondaryKey,
      :cancelKey,
    ) = widget;
    void close([AppDialogResult? result]) => _close(result);

    return AppDialogFrame(
      title: title,
      message: message,
      icon:
          illustration ??
          (icon == null
              ? null
              : AppDialogBadge(icon: icon, tone: tone, ringed: ringedIcon)),
      onClose: close,
      showClose: widget.dismissible,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            key: confirmKey,
            label: confirmLabel,
            variant: tone == AppDialogTone.destructive
                ? AppButtonVariant.destructive
                : AppButtonVariant.primary,
            isLoading: busy,
            onPressed: _confirm,
          ),
          if (secondaryLabel case final secondary?) ...[
            AppSpacing.vGapSm,
            AppButton(
              key: secondaryKey,
              label: secondary,
              variant: AppButtonVariant.secondary,
              onPressed: () => close(AppDialogResult.secondary),
            ),
          ],
          if (cancelLabel case final cancel?) ...[
            AppSpacing.vGapSm,
            Center(
              child: PressableContainer(
                key: cancelKey,
                onTap: close,
                child: Padding(
                  padding: AppSpacing.vSm,
                  child: Text(
                    cancel,
                    style: context.text.labelLarge?.copyWith(
                      color: tone == AppDialogTone.accent
                          ? colors.tertiary
                          : colors.error,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The app dialog's shell: close ✕ top-right, optional [icon] badge, title,
/// message and any [child] below (buttons, a form …). [AppDialog] builds on
/// it; dialogs with their own content (e.g. a form) use it directly.
/// Scrolls when the keyboard leaves too little room.
class AppDialogFrame extends StatelessWidget {
  const AppDialogFrame({
    required this.title,
    required this.child,
    this.footer,
    this.message,
    this.icon,
    this.onClose,
    this.closeKey,
    this.showClose = true,
    this.compact = false,
    super.key,
  }) : assert(!compact || icon == null, 'A compact dialog has no badge');

  final String title;
  final String? message;

  /// Badge above the title (already styled). None when null.
  final Widget? icon;
  final Widget child;

  /// Pinned under the scrolling content (e.g. buttons that must always be
  /// in sight). None when null.
  final Widget? footer;

  /// Close ✕ action; pops the dialog when null.
  final VoidCallback? onClose;

  /// Appium key of the close button (shared close key when null).
  final Key? closeKey;

  /// False hides the close ✕ (blocking dialogs); the top padding stays.
  final bool showClose;

  /// For a dialog with a lot of content (ride offer): title and message at
  /// the start, pinned beside the ✕, no badge, and narrower side padding.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final side = compact ? AppSpacing.md : AppSpacing.lg;
    final footer = this.footer;
    return Dialog(
      key: CommonWidgetKeys.dialog,
      // The close ✕ sits in its own fixed row above the scrolling content, so
      // the content never runs under it and it never moves with a scroll.
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (compact)
            _compactHeader(context)
          else if (!showClose)
            AppSpacing.vGapLg
          else
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _closeButton(context).withPadding(
                const EdgeInsetsDirectional.only(
                  top: AppSpacing.md,
                  end: AppSpacing.md,
                ),
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              // Above a footer the gap is split with the footer's own top
              // padding, so scrolled content never touches it.
              padding: EdgeInsets.fromLTRB(
                side,
                AppSpacing.none,
                side,
                footer == null ? side : AppSpacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!compact) ...[
                    if (icon != null) ...[
                      Center(child: icon),
                      AppSpacing.vGapLg,
                    ],
                    ..._titles(context),
                    AppSpacing.vGapLg,
                  ],
                  child,
                ],
              ),
            ),
          ),
          if (footer != null)
            footer.withPadding(
              EdgeInsets.fromLTRB(side, AppSpacing.sm, side, side),
            ),
        ],
      ),
    );
  }

  Widget _closeButton(BuildContext context) => AppCircleButton.close(
    key: closeKey,
    onTap: onClose ?? () => Navigator.of(context).pop(),
  );

  /// Title and message beside the close ✕, pinned above the content.
  Widget _compactHeader(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _titles(context),
        ),
      ),
      if (showClose) ...[AppSpacing.hGapSm, _closeButton(context)],
    ],
  ).withPadding(AppSpacing.allMd);

  List<Widget> _titles(BuildContext context) {
    final align = compact ? TextAlign.start : TextAlign.center;
    return [
      Text(
        title,
        key: CommonWidgetKeys.dialogTitle,
        textAlign: align,
        style: context.text.headlineSmall,
      ),
      if (message case final message?) ...[
        compact ? AppSpacing.vGapXxs : AppSpacing.vGapSm,
        Text(
          message,
          textAlign: align,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ];
  }
}

/// The dialog's round icon badge: a pale [tone] circle (with an inner ring
/// when [ringed]) holding the tinted [icon]. Used by [AppDialog] and by
/// dialogs built on [AppDialogFrame].
class AppDialogBadge extends StatelessWidget {
  const AppDialogBadge({
    required this.icon,
    this.tone = AppDialogTone.accent,
    this.ringed = false,
    super.key,
  });

  final Widget icon;
  final AppDialogTone tone;
  final bool ringed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = switch (tone) {
      AppDialogTone.destructive => colors.error,
      AppDialogTone.neutral => colors.onSurface,
      AppDialogTone.accent => colors.tertiary,
    };
    final iconColor = base;
    final tintedIcon = SizedBox.square(
      dimension: ringed ? AppSizes.iconXs : AppSizes.iconLg,
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
        child: icon,
      ),
    );
    return Container(
      width: AppSizes.dialogBadge,
      height: AppSizes.dialogBadge,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: base.withValues(alpha: AppOpacity.dragged),
      ),
      child: ringed
          ? Container(
              width: AppSizes.dialogBadgeInner,
              height: AppSizes.dialogBadgeInner,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: base.withValues(alpha: AppOpacity.disabledContent),
              ),
              child: tintedIcon,
            )
          : tintedIcon,
    );
  }
}
