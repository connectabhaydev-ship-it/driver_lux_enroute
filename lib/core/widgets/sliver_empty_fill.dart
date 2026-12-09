import 'package:material_ui/material_ui.dart';

/// An empty state (`AppEmptyState`) inside a `CustomScrollView`: fills the
/// space left under the slivers above it, so the empty state is centred in
/// the visible area. [bottom] keeps that area clear of an overlay such as
/// the floating nav bar (`context.bottomInset`). Put no spacer sliver after
/// it, or the centre shifts and the view scrolls.
class SliverEmptyFill extends StatelessWidget {
  const SliverEmptyFill({required this.child, this.bottom = 0, super.key});

  final Widget child;
  final double bottom;

  @override
  // `hasScrollBody: true` gives the child exactly the space left, without
  // asking for its intrinsic height (`AppEmptyState` uses a LayoutBuilder,
  // which can't answer); the empty state's own scroll view handles overflow.
  Widget build(BuildContext context) => SliverFillRemaining(
    child: Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: child,
    ),
  );
}
