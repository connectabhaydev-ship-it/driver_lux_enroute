import 'package:material_ui/material_ui.dart';

/// Text that wraps between words but never inside one. When the longest word
/// is wider than the space (a vehicle name like "Premium" on a narrow screen
/// or with large system text), the font shrinks just enough for it to fit;
/// otherwise it renders exactly like [Text].
class WordFitText extends StatelessWidget {
  const WordFitText(
    this.data, {
    this.style,
    this.maxLines,
    this.overflow,
    super.key,
  });

  final String data;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final base = DefaultTextStyle.of(context).style.merge(style);
      final fitted = _fit(context, base, constraints.maxWidth);
      return Text(data, style: fitted, maxLines: maxLines, overflow: overflow);
    },
  );

  /// [base], scaled down so the widest word fits [maxWidth]. Re-measured
  /// after each step: system text scaling can be nonlinear (Android scales
  /// small fonts up more), so one proportional step may not be enough.
  TextStyle _fit(BuildContext context, TextStyle base, double maxWidth) {
    var fontSize = base.fontSize;
    if (!maxWidth.isFinite || fontSize == null) return base;
    var style = base;
    for (var i = 0; i < _maxSteps; i++) {
      final widest = _widest(context, style);
      if (widest <= maxWidth || widest == 0) break;
      fontSize = fontSize! * maxWidth / widest * _stepFactor;
      style = base.copyWith(fontSize: fontSize);
    }
    return style;
  }

  double _widest(BuildContext context, TextStyle style) => data
      .split(RegExp(r'\s+'))
      .map((word) => _width(context, word, style))
      .fold<double>(0, (a, b) => a > b ? a : b);

  static const int _maxSteps = 4;

  /// A hair under the exact ratio, so rounding never leaves a word 1px wide.
  static const double _stepFactor = 0.98;

  double _width(BuildContext context, String word, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
