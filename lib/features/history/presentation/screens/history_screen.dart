import 'package:material_ui/material_ui.dart';

import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';

/// History tab of the dashboard.
// TODO(history): build the screen once its design is provided.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const String routeName = '/history';

  @override
  Widget build(BuildContext context) =>
      const AppScaffold(key: HistoryWidgetKeys.page, body: SizedBox.shrink());
}
