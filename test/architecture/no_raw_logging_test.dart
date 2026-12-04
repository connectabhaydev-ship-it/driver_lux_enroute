import 'package:flutter_test/flutter_test.dart';

import '../support/source_rules.dart';

/// Rule: all logging goes through `AppLogger` (`lib/core/services/logger_service/`).
void main() {
  test('no raw logging in lib/ — use AppLogger', () {
    final violations = findForbiddenUsages(
      {
        'print()': RegExp(r'(?<![\w.])print\('),
        'debugPrint()': RegExp(r'\bdebugPrint(Synchronously)?\('),
        'dart:developer': RegExp(r'''import\s+['"]dart:developer['"]'''),
        'package:logger': RegExp(r'''import\s+['"]package:logger/'''),
      },
      allowedFiles: {
        'lib/core/services/logger_service/console_logger_service.dart',
      },
    );
    expect(
      violations,
      isEmpty,
      reason: 'Use AppLogger instead:\n${violations.join('\n')}',
    );
  });
}
