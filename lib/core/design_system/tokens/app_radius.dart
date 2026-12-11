import 'package:flutter/widgets.dart';

/// Corner radius scale — Material 3 shape scale.
///
/// Three layers: `double` (custom shapes), [Radius], [BorderRadius] (most used).
/// Semantic tokens map components to the scale; change the mapping there,
/// not at call sites.
@immutable
abstract final class AppRadius {
  const AppRadius._();

  // ── Scale (M3 shape: none / extra-small / small / medium / large / extra-large / full) ──
  static const double none = 0;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double lgXl = 24; // between lg and xl
  static const double xl = 28;

  /// Stadium / circle. Larger than any widget so the ends are fully round.
  static const double full = 1000;

  /// Avatar corner radius as a share of its size (design: rounded-square avatar).
  static const double avatarRatio = 0.24;

  // ── Radius ──
  static const Radius radiusXs = Radius.circular(xs);
  static const Radius radiusSm = Radius.circular(sm);
  static const Radius radiusMd = Radius.circular(md);
  static const Radius radiusLg = Radius.circular(lg);
  static const Radius radiusXl = Radius.circular(xl);
  static const Radius radiusFull = Radius.circular(full);

  // ── BorderRadius ──
  static const BorderRadius rNone = BorderRadius.zero;
  static const BorderRadius rXs = BorderRadius.all(radiusXs);
  static const BorderRadius rSm = BorderRadius.all(radiusSm);
  static const BorderRadius rMd = BorderRadius.all(radiusMd);
  static const BorderRadius rLg = BorderRadius.all(radiusLg);
  static const BorderRadius rXl = BorderRadius.all(radiusXl);
  static const BorderRadius rFull = BorderRadius.all(radiusFull);

  // ── Semantic (M3 component defaults) ──
  static const BorderRadius button = rFull;
  static const BorderRadius input = rFull; // design: pill fields
  // Chat composer: a pill on one line (clamped to half its height), a rounded
  // box once it grows to more lines.
  static const BorderRadius composer = rXl;
  static const BorderRadius chip = rSm;

  /// The Rate Rider feedback box: a rounded box, not the pill [input].
  static const BorderRadius inputMultiline = chip;
  static const BorderRadius card = rMd;
  static const BorderRadius iconBox = BorderRadius.all(
    Radius.circular(9),
  ); // design: settings row icon box
  static const BorderRadius fab = rLg;
  static const BorderRadius dialog = rXl;
  static const BorderRadius snackBar = rXs;
  static const BorderRadius otpBox = rLg; // design: OTP boxes
  static const BorderRadius segment = rMd; // design: Upcoming / Past
  static const BorderRadius tripCard = BorderRadius.all(
    Radius.circular(lgXl),
  ); // design: trip history cards
  static const BorderRadius welcomeCard = BorderRadius.all(
    Radius.circular(lgXl),
  ); // design: welcome sign-in card
  static const BorderRadius checkbox = rSm; // design: checkbox outline
  static const BorderRadius checkboxFill = rXs; // design: checkbox inner fill

  /// Bottom sheets round only the top corners.
  static const BorderRadius bottomSheet = BorderRadius.vertical(top: radiusXl);

  /// Panel with rounded bottom corners (design: booking confirmation).
  static const BorderRadius panelBottom = BorderRadius.vertical(
    bottom: Radius.circular(lgXl),
  );

  /// Floating bottom nav bar, rounded on every corner (design).
  static const BorderRadius navigationBar = rXl;

  /// The other person's chat bubble: round, with a near-square "tail"
  /// corner at the bottom start, beside their photo (design: Chat).
  static const BorderRadiusDirectional chatBubble =
      BorderRadiusDirectional.only(
        topStart: radiusLg,
        topEnd: radiusLg,
        bottomStart: radiusXs,
        bottomEnd: radiusLg,
      );

  /// Our own chat bubble: the mirror, tail at the bottom end (design: Chat).
  static const BorderRadiusDirectional chatBubbleOwn =
      BorderRadiusDirectional.only(
        topStart: radiusLg,
        topEnd: radiusLg,
        bottomStart: radiusLg,
        bottomEnd: radiusXs,
      );
}
