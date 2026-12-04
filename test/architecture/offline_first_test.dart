import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Rule (docs/project/rules.md → "Offline-first"): every feature bloc / cubit caches its
/// screen data with HydratedBloc, so screens open instantly with the last data
/// and work offline. A bloc that must not be cached (forms, login / OTP,
/// payment, anything sensitive) says so with a marker comment directly above
/// the class:
///
/// ```dart
/// // cache: off — login form, holds credentials
/// class LoginBloc extends Bloc<LoginEvent, LoginState> { … }
/// ```
void main() {
  test('feature blocs are HydratedBloc / HydratedCubit or marked "cache: off"', () {
    final features = Directory('lib/features');
    if (!features.existsSync()) return;
    final declaration = RegExp(
      r'^class (\w+)[^{]*\bextends\s+(Bloc|Cubit|HydratedBloc|HydratedCubit)\b',
      multiLine: true,
    );
    final violations = <String>[];
    for (final file in features.listSync(recursive: true).whereType<File>()) {
      final isBlocFile =
          file.path.endsWith('.dart') &&
          file.path.contains('/presentation/bloc/');
      if (!isBlocFile) continue;
      final source = file.readAsStringSync();
      for (final match in declaration.allMatches(source)) {
        if (match[2]!.startsWith('Hydrated')) continue;
        final before = source.substring(0, match.start).trimRight().split('\n');
        final marked =
            before.isNotEmpty &&
            RegExp(r'^// cache: off — \S').hasMatch(before.last.trim());
        if (!marked) {
          violations.add('${file.path}: ${match[1]} extends ${match[2]}');
        }
      }
    }
    expect(
      violations,
      isEmpty,
      reason:
          'Extend HydratedBloc / HydratedCubit (toJson = data only), or add '
          '`// cache: off — <reason>` above the class:\n${violations.join('\n')}',
    );
  });
}
