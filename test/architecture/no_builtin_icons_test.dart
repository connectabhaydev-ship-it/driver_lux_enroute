import 'package:flutter_test/flutter_test.dart';

import '../support/source_rules.dart';

/// Rule: never add icons from Flutter's built-in sets. Every icon is supplied
/// by the designer as an asset (`assets/svgs/`, `assets/images/`) and used
/// through the generated `Assets` class.
void main() {
  test('no built-in Material / Cupertino icons in lib/', () {
    final violations = findForbiddenUsages({
      'Icons.*': RegExp(r'(?<![\w.])Icons\.'),
      'CupertinoIcons.*': RegExp(r'\bCupertinoIcons\.'),
      'package:cupertino_icons': RegExp(
        r'''import\s+['"]package:cupertino_icons/''',
      ),
    });
    expect(
      violations,
      isEmpty,
      reason:
          'Icons come from the provided design assets (Assets.svgs.*). Ask for the icon '
          'instead of using a built-in one:\n${violations.join('\n')}',
    );
  });
}
