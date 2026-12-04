import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Rules:
/// 1. A class with only static members (tokens, constants, utils) is
///    `abstract final class` with a private `const ClassName._();` —
///    never instantiated, never subclassed.
/// 2. Services and interceptors are singletons owned by GetIt: they are
///    constructed only in `injection_container.dart` (or their own file),
///    and everyone else resolves them (`getIt<X>()` or a shortcut).
/// 3. `@immutable` on every `abstract final` class and every value class
///    (…Model, …Entity, …Param(s), …State, …Event, …Args, …Response,
///    AppExceptions). Widget `State<T>` classes are mutable by design and exempt.
void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !f.path.startsWith('lib/generated/'))
      .where((f) => !f.path.contains('/l10n/app_localizations'))
      .where((f) => !f.path.endsWith('.g.dart'))
      .map((f) => (path: f.path, source: _stripComments(f.readAsStringSync())))
      .toList();

  test('static-only classes are abstract final', () {
    final violations = <String>[];
    final classDecl = RegExp(
      r'^((?:abstract |final |base |interface |sealed )*)class (\w+)([^{]*)\{',
      multiLine: true,
    );
    for (final file in files) {
      for (final match in classDecl.allMatches(file.source)) {
        final modifiers = match[1]!.trim();
        final name = match[2]!;
        final header = match[3]!;
        if (RegExp(r'\b(extends|implements|with)\b').hasMatch(header)) continue;

        final members = _topLevelMembers(file.source, match.end);
        final hasPrivateCtor = members.any(
          (m) => RegExp('^(const )?$name\\._\\(').hasMatch(m),
        );
        if (modifiers == 'abstract final' && !hasPrivateCtor) {
          violations.add(
            '${file.path}: $name needs a private constructor `const $name._();`',
          );
        }
        if (members.isEmpty) continue; // stub
        final staticOnly = members.every(
          (m) =>
              m.startsWith('static ') ||
              RegExp('^(const )?$name\\._\\(').hasMatch(m),
        );
        if (staticOnly && modifiers != 'abstract final') {
          violations.add(
            '${file.path}: $name has only static members → `abstract final class`',
          );
        }
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('services and interceptors are constructed only in DI', () {
    const allowedFiles = {
      'lib/injection_container.dart',
      // Static logger facade: default backend must exist before DI.
      'lib/core/services/logger_service/app_logger.dart',
    };
    final creation = RegExp(
      r'(?<![\w.])([A-Z]\w*(?:Service|Interceptor))(?:\.new\b|\()',
    );
    final violations = <String>[];
    for (final file in files) {
      final isFeatureDi = RegExp(r'^lib/features/\w+/inject_\w+\.dart$')
          .hasMatch(file.path);
      if (allowedFiles.contains(file.path) || isFeatureDi) continue;
      for (final match in creation.allMatches(file.source)) {
        final name = match[1]!;
        // A class's own file may declare its constructor.
        if (RegExp('class $name\\b').hasMatch(file.source)) continue;
        final line =
            '\n'.allMatches(file.source.substring(0, match.start)).length + 1;
        violations.add(
          '${file.path}:$line creates $name — resolve it from GetIt instead',
        );
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('value classes and abstract final classes are @immutable', () {
    final decl = RegExp(
      r'^((?:abstract |final |base |interface |sealed )*)class (\w+)(<[^>{]*>)?([^{]*)\{',
      multiLine: true,
    );
    final valueName = RegExp(
      r'(Model|Entity|Params?|State|Event|Args|Response)$',
    );
    final violations = <String>[];
    for (final file in files) {
      for (final match in decl.allMatches(file.source)) {
        final modifiers = match[1]!.trim();
        final name = match[2]!;
        final header = match[4]!;
        // Widget State classes are mutable by design; widgets are already
        // @immutable through `Widget` (e.g. `AppEmptyState` is a widget).
        if (RegExp(r'extends\s+(State<|StatelessWidget|StatefulWidget)')
            .hasMatch(header)) {
          continue;
        }
        final needsImmutable =
            modifiers == 'abstract final' ||
            valueName.hasMatch(name) ||
            name == 'AppExceptions';
        if (!needsImmutable) continue;
        final before = file.source.substring(0, match.start).trimRight();
        if (!before.endsWith('@immutable')) {
          final line =
              '\n'.allMatches(file.source.substring(0, match.start)).length + 1;
          violations.add('${file.path}:$line $name needs @immutable');
        }
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}

/// Removes `//` and `/* */` comments, keeping line breaks.
String _stripComments(String source) => source
    .replaceAllMapped(
      RegExp(r'/\*[\s\S]*?\*/'),
      (m) => m[0]!.replaceAll(RegExp(r'[^\n]'), ' '),
    )
    .replaceAllMapped(RegExp(r'//[^\n]*'), (m) => ' ' * m[0]!.length);

/// Top-level member declarations of the class body starting at [bodyStart]
/// (just after its `{`), with leading annotations removed.
List<String> _topLevelMembers(String source, int bodyStart) {
  final members = <String>[];
  final current = StringBuffer();
  var depth = 0;
  for (var i = bodyStart; i < source.length; i++) {
    final char = source[i];
    if (char == '{') depth++;
    if (char == '}') {
      if (depth == 0) break; // end of class body
      depth--;
      if (depth == 0) {
        current.write(char);
        members.add(current.toString());
        current.clear();
        continue;
      }
    }
    if (depth == 0) {
      current.write(char);
      if (char == ';') {
        members.add(current.toString());
        current.clear();
      }
    }
  }
  return members
      .map((m) => m.replaceAll(RegExp(r'@\w+(\([^)]*\))?\s*'), '').trim())
      .where((m) => m.isNotEmpty)
      .toList();
}
