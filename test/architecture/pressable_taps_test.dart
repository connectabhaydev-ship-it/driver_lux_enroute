import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Rule: custom tappable items get press feedback through `PressableContainer`
/// (`lib/core/widgets/pressable_container.dart`). No `InkWell` / `InkResponse`,
/// and no `GestureDetector` with tap / long-press callbacks anywhere else.
/// Material buttons keep their own (themed) feedback.
void main() {
  const allowedFiles = {'lib/core/widgets/pressable_container.dart'};
  final tapCallback = RegExp(
    r'\bon(Tap|TapUp|TapDown|DoubleTap|LongPress)\s*:',
  );

  test('tappable items use PressableContainer', () {
    final violations = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.startsWith('lib/generated/'))
        .where((f) => !allowedFiles.contains(f.path));

    for (final file in files) {
      final source = file.readAsStringSync().replaceAllMapped(
        RegExp(r'//[^\n]*'),
        (m) => ' ' * m[0]!.length,
      );
      for (final match in RegExp(
        r'\b(InkWell|InkResponse|GestureDetector)\(',
      ).allMatches(source)) {
        final widget = match[1]!;
        final args = _argumentsOf(source, match.end - 1);
        if (widget == 'GestureDetector' && !tapCallback.hasMatch(args)) {
          continue;
        }
        final line =
            '\n'.allMatches(source.substring(0, match.start)).length + 1;
        violations.add('${file.path}:$line uses $widget for taps');
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Wrap the item in PressableContainer(onTap: …) instead:\n${violations.join('\n')}',
    );
  });
}

/// Text between the `(` at [openIndex] and its matching `)`.
String _argumentsOf(String source, int openIndex) {
  var depth = 0;
  for (var i = openIndex; i < source.length; i++) {
    if (source[i] == '(') depth++;
    if (source[i] == ')' && --depth == 0) {
      return source.substring(openIndex + 1, i);
    }
  }
  return source.substring(openIndex + 1);
}
