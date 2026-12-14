import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/fare_details.dart';

/// A ride's fare lines with the server's labels: charges, then any discounts
/// under a subtotal, then the total (same card as the customer's fare
/// breakdown).
class RideFareBreakdown extends StatelessWidget {
  const RideFareBreakdown({
    required this.fare,
    required this.currencyCode,
    this.totalLabel,
    super.key,
  });

  final FareDetails fare;
  final String currencyCode;

  /// Label of the total row; defaults to "Total".
  final String? totalLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    String money(num amount) =>
        CurrencyUtils.format(amount, currencyCode: currencyCode);
    Widget row(FareCharge line, {bool discount = false}) => AppDetailRow(
      key: RidesWidgetKeys.detailsFareRow(line.key),
      label: line.label,
      value: money(discount ? -line.amount.abs() : line.amount),
    );
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in fare.charges) ...[row(line), AppSpacing.vGapSmd],
          if (fare.discounts.isNotEmpty) ...[
            AppDetailRow(
              key: RidesWidgetKeys.detailsFareSubtotalRow,
              label: l10n.kSubtotal,
              value: money(fare.subtotal ?? fare.total + fare.totalDiscount),
            ),
            AppSpacing.vGapSmd,
            for (final line in fare.discounts) ...[
              row(line, discount: true),
              AppSpacing.vGapSmd,
            ],
          ],
          AppSpacing.vGapXs,
          const CommonDivider(),
          AppSpacing.vGapMd,
          Row(
            key: RidesWidgetKeys.detailsFareTotalRow,
            children: [
              Expanded(
                child: Text(totalLabel ?? l10n.kTotal, style: text.titleMedium),
              ),
              AppSpacing.hGapMd,
              Text(money(fare.total), style: text.headlineSmall),
            ],
          ),
        ],
      ),
    );
  }
}
