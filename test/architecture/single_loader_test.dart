import 'package:flutter_test/flutter_test.dart';

import '../support/source_rules.dart';

/// Rule: every loading spinner is `AppLoadingIndicator`
/// (`lib/core/widgets/app_loading_indicator.dart`). No raw progress indicators.
void main() {
  test('loaders use AppLoadingIndicator', () {
    final violations = findForbiddenUsages(
      {
        'CircularProgressIndicator': RegExp(
          r'\bCircularProgressIndicator(\.adaptive)?\(',
        ),
        'LinearProgressIndicator': RegExp(r'\bLinearProgressIndicator\('),
        'CupertinoActivityIndicator': RegExp(r'\bCupertinoActivityIndicator\('),
        'RefreshProgressIndicator': RegExp(r'\bRefreshProgressIndicator\('),
      },
      allowedFiles: {'lib/core/widgets/app_loading_indicator.dart'},
    );
    expect(
      violations,
      isEmpty,
      reason: 'Use AppLoadingIndicator:\n${violations.join('\n')}',
    );
  });
}
