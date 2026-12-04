import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Rules for Appium widget keys (docs/project/rules.md → "Appium widget keys"):
/// - Keys live only in `lib/core/widget_keys/`: `CommonWidgetKeys`
///   (`common_widget_keys.dart`) and one `<Feature>WidgetKeys` per feature
///   (`<feature>_widget_keys.dart`, named after a folder in `lib/features/`).
/// - Values are unique across all classes and follow
///   `<feature>_<screen>_<element><Type>` (lowerCamelCase parts).
/// - Each class uses only its own prefix: `common_` or the feature folder in
///   lowerCamelCase (`booking_history/` → `bookingHistory_`).
/// - No inline string keys (`Key('…')`, `ValueKey('…')`) anywhere else in lib/.
void main() {
  final keyFiles = _keyFiles();

  test('key files exist', () {
    expect(
      keyFiles.map((f) => f.path),
      contains('lib/core/widget_keys/common_widget_keys.dart'),
    );
  });

  test('every key value is unique across all key classes', () {
    final seen = <String, String>{};
    final duplicates = <String>[];
    for (final file in keyFiles) {
      for (final key in _keyLiterals(file)) {
        final previous = seen[key];
        if (previous != null) {
          duplicates.add('$key in ${file.path} and $previous');
        }
        seen[key] = file.path;
      }
    }
    expect(duplicates, isEmpty, reason: duplicates.join('\n'));
  });

  test('every key follows <feature>_<screen>_<element>', () {
    // lowerCamelCase parts joined by `_`; an id (`{id}`) may stand for the element.
    const part = r'(?:[a-z][a-zA-Z0-9]*|\{id\})';
    final pattern = RegExp(
      '^[a-z][a-zA-Z0-9]*_[a-z][a-zA-Z0-9]*_$part(?:_$part)*\$',
    );
    final bad = [
      for (final file in keyFiles)
        for (final key in _keyLiterals(file))
          if (!pattern.hasMatch(key)) '${file.path}: $key',
    ];
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('each key class uses only its own feature prefix', () {
    final bad = <String>[];
    for (final file in keyFiles) {
      final prefix = _expectedPrefix(file.path);
      for (final key in _keyLiterals(file)) {
        if (!key.startsWith('${prefix}_')) {
          bad.add('${file.path}: $key should start with ${prefix}_');
        }
      }
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('each key file matches a feature folder (or common)', () {
    final features = Directory('lib/features')
        .listSync()
        .whereType<Directory>()
        .map((d) => d.path.split('/').last)
        .toSet();
    final orphans = [
      for (final file in keyFiles)
        if (_fileFeature(file.path) != 'common' &&
            !features.contains(_fileFeature(file.path)))
          file.path,
    ];
    expect(
      orphans,
      isEmpty,
      reason: 'No lib/features/<name> for:\n${orphans.join('\n')}',
    );
  });

  test('widget_keys.dart exports every key file', () {
    final barrel = File('lib/core/widget_keys/widget_keys.dart')
        .readAsStringSync();
    final missing = [
      for (final file in keyFiles)
        if (!barrel.contains("'${file.uri.pathSegments.last}'")) file.path,
    ];
    expect(
      missing,
      isEmpty,
      reason:
          'Export these from lib/core/widget_keys/widget_keys.dart:\n${missing.join('\n')}',
    );
  });

  test('QA mapping (docs/appium_keys_mapping.md) is up to date', () {
    final mapping = File('docs/appium_keys_mapping.md').readAsStringSync();
    // Key column: `value` in backticks, dynamic ids shown as <id>.
    final documented =
        RegExp(r'\| `([a-z][\w<>.…-]*_[\w<>.…-]+)` \| `\w+WidgetKeys\.')
            .allMatches(mapping)
            .map((m) => m.group(1)!.replaceAll(RegExp(r'<[^>]*>|…'), '{id}'))
            .toSet();
    final declared = {for (final file in keyFiles) ..._keyLiterals(file)};
    expect(
      documented,
      declared,
      reason:
          'Run `python3 tool/generate_key_mapping.py` and commit the md/xlsx.',
    );
  });

  test('no inline string keys outside the key classes', () {
    final keyPaths = keyFiles.map((f) => f.path).toSet();
    final inline = RegExp(r'''\b(Value)?Key(<String>)?\(\s*['"]''');
    final bad = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (f) =>
              f.path.endsWith('.dart') && !f.path.startsWith('lib/generated/'),
        )
        .where((f) => !keyPaths.contains(f.path));
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].trimLeft().startsWith('//')) continue;
        if (inline.hasMatch(lines[i])) bad.add('${file.path}:${i + 1}');
      }
    }
    expect(
      bad,
      isEmpty,
      reason:
          'Add the key to CommonWidgetKeys / <Feature>WidgetKeys instead:\n${bad.join('\n')}',
    );
  });
}

/// Every `*_widget_keys.dart` in `lib/core/widget_keys/`.
List<File> _keyFiles() =>
    Directory('lib/core/widget_keys')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('_widget_keys.dart'))
        .toList();

/// Key values in [file]; a builder's interpolated id is written as `{id}`.
List<String> _keyLiterals(File file) =>
    RegExp(r"ValueKey<String>\(\s*'([^']*)'")
        .allMatches(file.readAsStringSync())
        .map(
          (m) => m
              .group(1)!
              .replaceAll(RegExp(r'\$\{[^}]*\}|\$[a-zA-Z_]\w*'), '{id}'),
        )
        .map(
          (key) => key.replaceAll('{id}-{id}-{id}', '{id}'),
        ) // a date id is one id
        .toList();

/// File name without `_widget_keys.dart` (`common`, `splash`, `booking_history`).
String _fileFeature(String path) =>
    path.split('/').last.replaceFirst('_widget_keys.dart', '');

/// `common`, or the feature folder in lowerCamelCase (`booking_history` → `bookingHistory`).
String _expectedPrefix(String path) {
  final parts = _fileFeature(path).split('_');
  return parts.first +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}
