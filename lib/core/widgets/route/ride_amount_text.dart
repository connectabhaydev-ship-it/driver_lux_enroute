import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/extensions.dart';

/// A ride card's amount (e.g. `$80`): Large Text (18), bold, one line. The
/// `RideSummaryCard` trailing on Earnings and History.
class RideAmountText extends StatelessWidget {
  const RideAmountText(this.amount, {super.key});

  /// Already formatted.
  final String amount;

  @override
  Widget build(BuildContext context) => Text(
    amount,
    style: context.text.titleMedium?.copyWith(fontWeight: AppFonts.bold),
    maxLines: 1,
  );
}
