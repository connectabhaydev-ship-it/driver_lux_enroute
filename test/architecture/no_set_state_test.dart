import 'package:flutter_test/flutter_test.dart';

import '../support/source_rules.dart';

/// Rule: never call `setState`. UI state lives in a Cubit/Bloc; purely visual
/// widget-local state uses `ValueNotifier` + `ValueListenableBuilder`.
/// `StatefulWidget` is still fine for owning controllers and animations.
void main() {
  test('no setState in lib/ — use a Cubit/Bloc or ValueNotifier', () {
    final violations = findForbiddenUsages({
      'setState()': RegExp(r'\bsetState\s*\('),
    });
    expect(
      violations,
      isEmpty,
      reason:
          'Move this state into a Cubit/Bloc (or a ValueNotifier for purely visual '
          'widget state):\n${violations.join('\n')}',
    );
  });
}
