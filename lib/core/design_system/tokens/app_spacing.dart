import 'package:flutter/widgets.dart';

import 'app_sizes.dart';

/// Spacing scale on a 4 dp grid (Material 3 layout).
/// Never use raw numbers for padding, margins or gaps — use these tokens.
///
/// - Scale: `AppSpacing.md` (double)
/// - Insets: `AppSpacing.allMd`, `AppSpacing.hMd`, `AppSpacing.vMd`, `AppSpacing.screen`
/// - Gaps: `AppSpacing.vGapMd` (vertical, in a Column), `AppSpacing.hGapMd` (horizontal, in a Row)
@immutable
abstract final class AppSpacing {
  const AppSpacing._();

  // ── Scale ──
  static const double none = 0;
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double smd = 12;
  static const double md = 16;
  static const double mlg = 20;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;
  static const double xxxl = 48;
  static const double huge = 64;

  // ── Semantic ──

  /// Horizontal padding of a screen's content (M3 compact window margin).
  static const double screenHorizontal = md;

  /// Space between items in a list or grid (M3 gutter on compact screens).
  static const double gutter = md;

  /// Space between items inside a group (label and field, icon and text).
  static const double inline = sm;

  /// Padding inside cards and tiles.
  static const double cardPadding = md;

  /// Space between sections of a screen.
  static const double section = lg;

  /// Least space kept between a focused field and the keyboard (min 50).
  static const double keyboardGap = huge;

  /// Start/end inset of a text field's content, icons and prefixes.
  static const double inputHorizontal = md;

  // ── EdgeInsets: all sides ──
  static const EdgeInsets allXs = EdgeInsets.all(xs);
  static const EdgeInsets allSm = EdgeInsets.all(sm);
  static const EdgeInsets allSmd = EdgeInsets.all(smd);
  static const EdgeInsets allMd = EdgeInsets.all(md);
  static const EdgeInsets allLg = EdgeInsets.all(lg);
  static const EdgeInsets allXl = EdgeInsets.all(xl);

  // ── EdgeInsets: horizontal ──
  static const EdgeInsets hXs = EdgeInsets.symmetric(horizontal: xs);
  static const EdgeInsets hSm = EdgeInsets.symmetric(horizontal: sm);
  static const EdgeInsets hSmd = EdgeInsets.symmetric(horizontal: smd);
  static const EdgeInsets hMd = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets hLg = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets hXl = EdgeInsets.symmetric(horizontal: xl);

  // ── EdgeInsets: vertical ──
  static const EdgeInsets vXxs = EdgeInsets.symmetric(vertical: xxs);
  static const EdgeInsets vXs = EdgeInsets.symmetric(vertical: xs);
  static const EdgeInsets vSm = EdgeInsets.symmetric(vertical: sm);
  static const EdgeInsets vSmd = EdgeInsets.symmetric(vertical: smd);
  static const EdgeInsets vMd = EdgeInsets.symmetric(vertical: md);
  static const EdgeInsets vLg = EdgeInsets.symmetric(vertical: lg);
  static const EdgeInsets vXl = EdgeInsets.symmetric(vertical: xl);

  // ── EdgeInsets: semantic ──
  static const EdgeInsets screen = EdgeInsets.symmetric(
    horizontal: screenHorizontal,
  );
  static const EdgeInsets screenWithVertical = EdgeInsets.symmetric(
    horizontal: screenHorizontal,
    vertical: md,
  );

  /// Sides and top only: an unpadded screen whose list ends with its own gap
  /// and scrolls behind the bottom bar.
  static const EdgeInsets screenWithTop = EdgeInsets.fromLTRB(
    screenHorizontal,
    md,
    screenHorizontal,
    none,
  );
  static const EdgeInsets card = EdgeInsets.all(cardPadding);

  /// Welcome tagline side inset (design: wraps to two centred lines).
  static const EdgeInsets taglineHorizontal = EdgeInsets.symmetric(
    horizontal: xxxl,
  );

  /// Floating bottom nav bar: inside the black bar, beside the logo and tabs.
  static const EdgeInsets navigationBar = EdgeInsets.symmetric(horizontal: sm);

  /// One bottom nav slot (logo or tab): above and below its content. Tabs fill
  /// the bar's full height, so the whole slot is tappable.
  static const EdgeInsets navigationSlot = EdgeInsets.symmetric(vertical: mlg);

  /// Compact toast content (the small ✕ sits close to the end edge).
  static const EdgeInsetsDirectional toast = EdgeInsetsDirectional.fromSTEB(
    smd,
    sm,
    xs,
    sm,
  );

  /// Text field content: [inputHorizontal] start/end; top/bottom fill the
  /// field to exactly [AppSizes.inputHeight] (52) around one line of text.
  static const EdgeInsets input = EdgeInsets.symmetric(
    horizontal: inputHorizontal,
    vertical: (AppSizes.inputHeight - AppSizes.inputTextLine) / 2,
  );

  /// Chat text bubble: 16 start/end, 12 top/bottom (design: Chat).
  static const EdgeInsets chatBubble = EdgeInsets.symmetric(
    horizontal: md,
    vertical: smd,
  );

  // ── Gaps: vertical (between children of a Column) ──
  static const SizedBox vGapXxs = SizedBox(height: xxs);
  static const SizedBox vGapXs = SizedBox(height: xs);
  static const SizedBox vGapSm = SizedBox(height: sm);
  static const SizedBox vGapSmd = SizedBox(height: smd);
  static const SizedBox vGapMd = SizedBox(height: md);
  static const SizedBox vGapMlg = SizedBox(height: mlg);
  static const SizedBox vGapLg = SizedBox(height: lg);
  static const SizedBox vGapXl = SizedBox(height: xl);
  static const SizedBox vGapXxl = SizedBox(height: xxl);
  static const SizedBox vGapXxxl = SizedBox(height: xxxl);

  // ── Gaps: horizontal (between children of a Row) ──
  static const SizedBox hGapXxs = SizedBox(width: xxs);
  static const SizedBox hGapXs = SizedBox(width: xs);
  static const SizedBox hGapSm = SizedBox(width: sm);
  static const SizedBox hGapSmd = SizedBox(width: smd);
  static const SizedBox hGapMd = SizedBox(width: md);
  static const SizedBox hGapMlg = SizedBox(width: mlg);
  static const SizedBox hGapLg = SizedBox(width: lg);
  static const SizedBox hGapXl = SizedBox(width: xl);
}
