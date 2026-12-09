import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// A read-only "label · value" line: grey label on the start, the value
/// on the end (Ride Summary trip details). Long values wrap.
class AppDetailRow extends StatelessWidget {
  const AppDetailRow({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    // The value takes only the width it needs (up to a cap, then wraps) and
    // sits on the end; the label gets the rest (same as the customer app).
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          AppSpacing.hGapMd,
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth:
                  constraints.maxWidth * AppSizes.detailRowValueMaxFraction,
            ),
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: text.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}
