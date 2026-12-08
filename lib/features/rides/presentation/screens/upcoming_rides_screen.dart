import 'package:material_ui/material_ui.dart';

import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';

/// Upcoming Rides tab of the dashboard.
// TODO(rides): build the screen once its design is provided.
class UpcomingRidesScreen extends StatelessWidget {
  const UpcomingRidesScreen({super.key});

  static const String routeName = '/upcoming-rides';

  @override
  Widget build(BuildContext context) =>
      const AppScaffold(key: RidesWidgetKeys.page, body: SizedBox.shrink());
}
