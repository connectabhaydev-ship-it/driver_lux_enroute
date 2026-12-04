import 'package:flutter_test/flutter_test.dart';

import '../support/source_rules.dart';

/// Rule: spacing and timing come from tokens only — `AppSpacing` / `AppSizes`
/// for space, `AppMotion` for durations — never raw numbers. Token files and
/// network config (`lib/core/network/constants/`) are exempt.
void main() {
  const exempt = {
    'lib/core/design_system/tokens/',
    'lib/core/network/constants/',
    'lib/core/constants/',
  };

  test('no raw numbers in SizedBox / EdgeInsets — use AppSpacing / AppSizes', () {
    // A numeric literal anywhere inside the constructor's parentheses.
    const number = r'[^()]*?(?<![\w.])\d+(\.\d+)?(?![\w])';
    final violations = findForbiddenUsagesMultiline({
      'SizedBox(height/width: <number>)': RegExp(
        r'SizedBox(\.square)?\(\s*(height|width|dimension)\s*:\s*\d',
      ),
      'EdgeInsets(<number>)': RegExp(
        'EdgeInsets(Directional)?\\.(all|symmetric|only|fromLTRB|fromSTEB)\\($number',
      ),
    }, excludedDirs: exempt);
    expect(
      violations,
      isEmpty,
      reason:
          'Use AppSpacing / AppSizes tokens (add one if none fits):\n${violations.join('\n')}',
    );
  });

  test('no raw Duration literals — use AppMotion', () {
    final violations = findForbiddenUsagesMultiline({
      'Duration(<unit>: <number>)': RegExp(
        r'Duration\(\s*(microseconds|milliseconds|seconds|minutes|hours|days)\s*:\s*\d',
      ),
    }, excludedDirs: exempt);
    expect(
      violations,
      isEmpty,
      reason:
          'Use an AppMotion token (add one if none fits):\n${violations.join('\n')}',
    );
  });
}
