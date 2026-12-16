import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';
import '../motion/motion.dart';

/// Centered illustration, title, message and optional action. Sizes and
/// gaps follow the design (image box 240, image→title 4, title→message 12,
/// message→action 48).
/// (design: "No upcoming rides — Plan your next trip …").
///
/// ```dart
/// AppEmptyState(
///   image: UniversalImage(path: Assets.images.noHistory.path),
///   title: l10n.kNoUpcomingRides,
///   message: l10n.kNoUpcomingRidesMessage,
/// )
/// ```
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.title,
    this.image,
    this.message,
    this.action,
    this.physics,
    this.imageSize = AppSizes.emptyStateImage,
    this.imageGap = AppSpacing.xs,
    this.animateEntrance = true,
    super.key,
  });

  /// A provided illustration (sized to [imageSize]).
  final Widget? image;

  /// Side of the square box the [image] is laid out in.
  final double imageSize;

  /// Gap between the [image] and the title.
  final double imageGap;
  final String title;
  final String? message;

  /// Optional button under the text, e.g. an [AppButton].
  final Widget? action;

  /// Pass [AlwaysScrollableScrollPhysics] under a pull to refresh, so the
  /// empty state can be pulled even when it fits the screen.
  final ScrollPhysics? physics;

  /// Fades and rises into place. Off on a pushed page that opens with it: the
  /// page transition already brings it in, and a second one looks jerky.
  final bool animateEntrance;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // Fills the available height (content centred) so the whole area can be
    // dragged; falls back to the content's own height when unbounded.
    builder: (context, constraints) => SingleChildScrollView(
      physics: physics,
      padding: AppSpacing.screen,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: constraints.hasBoundedHeight
              ? (constraints.maxHeight - AppSpacing.screen.vertical).clamp(
                  0,
                  double.infinity,
                )
              : 0,
        ),
        child: Center(
          child: animateEntrance
              ? EntranceAnimation(child: _content(context))
              : _content(context),
        ),
      ),
    ),
  );

  Widget _content(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (image != null) ...[
        SizedBox.square(dimension: imageSize, child: image),
        SizedBox(height: imageGap),
      ],
      Text(
        title,
        textAlign: TextAlign.center,
        style: context.text.headlineSmall,
      ),
      if (message != null) ...[
        AppSpacing.vGapSmd,
        Text(
          message!,
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
      if (action != null) ...[AppSpacing.vGapXxxl, action!],
    ],
  );
}
