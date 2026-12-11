import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../buttons/app_circle_button.dart';

/// Screen app bar (design: ← in a white circle, title next to it, optional
/// actions on the right — ⋮, +, "Edit").
///
/// The back button shows when the route can pop (or [showBack] is true) and
/// calls [onBack] or `Navigator.maybePop`. [centerTitle] centres the title
/// (tab screens such as "History") and uses the shorter
/// [AppSizes.tabAppBarHeight], as there is no back button to fit.
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    this.title,
    this.subtitle,
    this.actions = const [],
    this.showBack,
    this.onBack,
    this.centerTitle = false,
    super.key,
  });

  final String? title;

  /// A small line under [title] (e.g. the chat's car or "Online").
  final String? subtitle;

  /// Right-side widgets, e.g. `AppCircleButton(icon: …)`, `AppTextLink(…)`.
  final List<Widget> actions;

  /// Null = automatic (shown when the route can pop).
  final bool? showBack;
  final VoidCallback? onBack;
  final bool centerTitle;

  @override
  Size get preferredSize => Size.fromHeight(_height);

  double get _height =>
      centerTitle ? AppSizes.tabAppBarHeight : AppSizes.appBarHeight;

  @override
  Widget build(BuildContext context) {
    final canPop = showBack ?? Navigator.of(context).canPop();
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: AppSpacing.screenHorizontal,
      toolbarHeight: _height,
      centerTitle: centerTitle,
      title: Row(
        mainAxisSize: centerTitle ? MainAxisSize.min : MainAxisSize.max,
        children: [
          if (canPop) ...[
            AppCircleButton.back(
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
            ),
            AppSpacing.hGapMd,
          ],
          if (title != null)
            Flexible(
              fit: centerTitle ? FlexFit.loose : FlexFit.tight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: centerTitle
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      color: context.colors.onSurface,
                    ),
                  ),
                  if (subtitle case final line?)
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        // Ellipsis clips to the line: 100% would crop the glyphs.
                        height: AppTextStyles.captionMediumLineHeight,
                        color: context.colors.onSurface,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        // The bar's height is fixed and Material caps only the title's scale.
        for (final action in actions) ...[
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppSizes.appBarActionMaxTextScale,
            child: action,
          ),
          AppSpacing.hGapSm,
        ],
        const SizedBox(width: AppSpacing.screenHorizontal - AppSpacing.sm),
      ],
    );
  }
}
