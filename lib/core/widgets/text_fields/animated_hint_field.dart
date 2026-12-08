import 'package:material_ui/material_ui.dart';

import '../../motion/vertical_text_cycler.dart';
import '../pressable_container.dart';
import 'custom_form_field.dart';

/// A [CustomFormField] whose placeholder rotates through [hints], each sliding
/// up and fading in (search-bar style). Field look is unchanged.
///
/// The hints cycle only while the field is empty and unfocused: focusing
/// pauses them, typing hides them, and clearing + unfocusing resumes them.
/// The screen owns [controller] and [focusNode] (and disposes them).
///
/// ```dart
/// AnimatedHintField(controller: _search, focusNode: _searchFocus, hints: [l10n.kA, l10n.kB])
/// AnimatedHintField(readOnly: true, onTap: _openSearch, hints: [l10n.kA, l10n.kB])
/// ```
class AnimatedHintField extends StatelessWidget {
  const AnimatedHintField({
    required this.hints,
    this.controller,
    this.focusNode,
    this.readOnly = false,
    this.onTap,
    this.prefixIcon,
    this.onChanged,
    this.onFieldSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.contentPadding,
    super.key,
  });

  /// Needed for typing; without it (and [focusNode]) the hints always cycle.
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// A tap-only field (e.g. opens a search screen via [onTap]): it never takes
  /// focus, and hints keep cycling since nothing is typed here.
  final bool readOnly;
  final VoidCallback? onTap;

  /// Placeholder texts, shown in order and looped (at least one).
  final List<String> hints;
  final String? prefixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    final focusNode = this.focusNode;
    final cycler = (readOnly || controller == null || focusNode == null)
        ? VerticalTextCycler(texts: hints)
        // Only the hint rebuilds on focus / text changes, not the field.
        : ListenableBuilder(
            listenable: Listenable.merge([controller, focusNode]),
            builder: (context, _) => VerticalTextCycler(
              texts: hints,
              animate: controller.text.isEmpty && !focusNode.hasFocus,
            ),
          );
    final field = CustomFormField(
      controller: controller,
      focusNode: focusNode,
      readOnly: readOnly,
      // Read-only here means tap-through (opens search), not view-only.
      greyOutWhenLocked: false,
      onTap: readOnly ? null : onTap,
      prefixIcon: prefixIcon,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      contentPadding: contentPadding,
      hint: cycler,
    );
    if (!readOnly) return field;
    // Tap-only: the field never takes focus (no focus outline or cursor);
    // the tap goes to PressableContainer (press effect, button semantics).
    return PressableContainer(
      onTap: onTap,
      child: ExcludeFocus(child: IgnorePointer(child: field)),
    );
  }
}
