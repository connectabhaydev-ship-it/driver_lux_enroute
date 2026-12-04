import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/source_rules.dart';

/// Rule (docs/project/rules.md → "Focus nodes and controllers"): `FocusNode`s and
/// controllers are created as fields of the screen's `State`, passed down to
/// child widgets, and disposed in `dispose()`. Never created inline as an
/// argument (`focusNode: FocusNode()`), which leaks a new one on every build.
void main() {
  const types = [
    'FocusNode',
    'TextEditingController',
    'ScrollController',
    'PageController',
  ];

  test('no inline FocusNode / controller arguments', () {
    final violations = findForbiddenUsagesMultiline({
      for (final type in types)
        'inline $type()': RegExp('\\b\\w+\\s*:\\s*$type\\('),
    });
    expect(
      violations,
      isEmpty,
      reason:
          'Create it as a State field and dispose it:\n${violations.join('\n')}',
    );
  });

  test('every FocusNode / controller field is disposed in the same file', () {
    final creation = RegExp('\\b(\\w+)\\s*=\\s*(${types.join('|')})\\(');
    final violations = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (f) =>
              f.path.endsWith('.dart') && !f.path.startsWith('lib/generated/'),
        );
    for (final file in files) {
      final source = file.readAsStringSync();
      for (final match in creation.allMatches(source)) {
        final name = match[1]!;
        if (!RegExp('\\b$name\\??\\.dispose\\(\\)').hasMatch(source)) {
          violations.add('${file.path}: $name (${match[2]}) is never disposed');
        }
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
