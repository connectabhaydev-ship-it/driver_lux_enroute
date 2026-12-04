import 'package:flutter_test/flutter_test.dart';

import '../support/source_rules.dart';

/// Rule (docs/project/rules.md → "No hard-coded text"): user-facing text comes
/// from the ARB files (`context.l10n` / `appL10n`). Non-translatable symbols
/// live in `AppStrings`. Logs, keys and exception messages are not UI text.
void main() {
  test('no string literals as UI text', () {
    // A quote, then a letter before any interpolation: real words, not '',
    // symbols like '—' or pure data like '${a} (${b})'.
    const literal = r"""\s*['"][^'"\n$]*[A-Za-z]""";
    const params =
        'label|hintText|helperText|errorText|title|subtitle|message|confirmLabel|'
        'cancelLabel|semanticLabel|tooltip|labelText|counterText|buttonText|value';
    final violations = findForbiddenUsagesMultiline({
      "Text('…')": RegExp(
        '\\b(Text|SelectableText|TextSpan)\\(\\s*(text:)?$literal',
      ),
      "<param>: '…'": RegExp('\\b($params):$literal'),
    });
    expect(
      violations,
      isEmpty,
      reason:
          'Add the text to app_en.arb and use context.l10n / appL10n:\n${violations.join('\n')}',
    );
  });
}
