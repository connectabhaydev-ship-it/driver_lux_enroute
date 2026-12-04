import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Rule: app enums (statuses, types, tabs, purposes …) live in `core/enums/`,
/// one per file, exported from `enums.dart`. Features never declare their
/// own. UI text and colours are an extension in the enum's own file.
void main() {
  test('no enums declared in lib/features — use core/enums', () {
    final enumDecl = RegExp(r'^\s*enum\s+\w+', multiLine: true);
    final violations = Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => enumDecl.hasMatch(f.readAsStringSync()))
        .map((f) => f.path)
        .toList();
    expect(
      violations,
      isEmpty,
      reason: 'Move these enums to lib/core/enums/:\n${violations.join('\n')}',
    );
  });

  test('every core/enums file is exported from enums.dart', () {
    final barrel = File('lib/core/enums/enums.dart').readAsStringSync();
    final missing = Directory('lib/core/enums')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((name) => name != 'enums.dart' && name.endsWith('.dart'))
        .where((name) => !barrel.contains("export '$name';"))
        .toList();
    expect(missing, isEmpty, reason: 'Export from enums.dart: $missing');
  });
}
