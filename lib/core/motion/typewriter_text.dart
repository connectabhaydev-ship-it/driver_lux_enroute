import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/app_motion.dart';
import '../design_system/tokens/app_opacity.dart';

/// Types [text] in once, character by character, the first time it's built.
///
/// The untyped part is laid out but invisible, so the size never jumps while
/// typing. Rebuilds (or a new [text]) never replay it; screen readers always
/// get the full text. With "reduce motion" on, the text shows at once.
class TypewriterText extends StatelessWidget {
  const TypewriterText(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final chars = text.characters;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduceMotion
          ? Duration.zero
          : AppMotion.typewriterChar * chars.length,
      builder: (context, progress, _) {
        final typed = (chars.length * progress).round();
        final color = style?.color ?? DefaultTextStyle.of(context).style.color;
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(text: chars.take(typed).string),
              TextSpan(
                text: chars.skip(typed).string,
                style: TextStyle(
                  color: color?.withValues(alpha: AppOpacity.invisible),
                ),
              ),
            ],
          ),
          style: style,
        );
      },
    );
  }
}
