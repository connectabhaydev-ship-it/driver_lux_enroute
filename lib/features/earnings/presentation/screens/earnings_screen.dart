import 'package:material_ui/material_ui.dart';

import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';

/// Earnings tab of the dashboard.
// TODO(earnings): build the screen once its design is provided.
class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  static const String routeName = '/earnings';

  @override
  Widget build(BuildContext context) =>
      const AppScaffold(key: EarningsWidgetKeys.page, body: SizedBox.shrink());
}
