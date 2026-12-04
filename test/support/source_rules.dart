import 'dart:io';

/// Scans hand-written Dart files in `lib/` (generated code excluded) and
/// returns `path:line uses <name>` for every line matching a [forbidden]
/// pattern. Comment lines are ignored. Used by `test/architecture/`.
List<String> findForbiddenUsages(
  Map<String, RegExp> forbidden, {
  Set<String> allowedFiles = const {},
}) {
  final violations = <String>[];
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !f.path.startsWith('lib/generated/'))
      .where((f) => !f.path.contains('/l10n/app_localizations'))
      .where(
        (f) => !f.path.endsWith('.g.dart') && !f.path.endsWith('.freezed.dart'),
      )
      .where((f) => !allowedFiles.contains(f.path));

  for (final file in files) {
    final lines = file.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trimLeft();
      if (line.startsWith('//')) continue;
      forbidden.forEach((name, pattern) {
        if (pattern.hasMatch(line)) {
          violations.add('${file.path}:${i + 1} uses $name');
        }
      });
    }
  }
  return violations;
}

/// Like [findForbiddenUsages] but matches across lines (for constructors that
/// `dart format` splits), with `//` comments stripped. Files under any of
/// [excludedDirs] are skipped.
List<String> findForbiddenUsagesMultiline(
  Map<String, RegExp> forbidden, {
  Set<String> excludedDirs = const {},
}) {
  final violations = <String>[];
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !f.path.startsWith('lib/generated/'))
      .where((f) => !f.path.contains('/l10n/app_localizations'))
      .where(
        (f) => !f.path.endsWith('.g.dart') && !f.path.endsWith('.freezed.dart'),
      )
      .where((f) => !excludedDirs.any(f.path.startsWith));

  for (final file in files) {
    // Blank out comments but keep line breaks so offsets map to line numbers.
    final source = file.readAsStringSync().replaceAllMapped(
      RegExp(r'//[^\n]*'),
      (m) => ' ' * m[0]!.length,
    );
    forbidden.forEach((name, pattern) {
      for (final match in pattern.allMatches(source)) {
        final line =
            '\n'.allMatches(source.substring(0, match.start)).length + 1;
        violations.add('${file.path}:$line uses $name');
      }
    });
  }
  return violations;
}
