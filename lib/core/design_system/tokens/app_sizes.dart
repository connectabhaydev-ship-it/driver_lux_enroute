import 'package:flutter/widgets.dart';

/// Component sizes, icon sizes and border widths.
/// Defaults follow Material 3 and platform accessibility guidelines.
@immutable
abstract final class AppSizes {
  const AppSizes._();

  // ── Touch targets ──

  /// Minimum tappable size (M3 / Android accessibility: 48 dp; iOS HIG: 44 pt).
  static const double minTouchTarget = 48;
  static const Size minTouchTargetSize = Size.square(minTouchTarget);

  // ── Icons ──
  /// Glyph inside a small badge (design: rating star, 12).
  static const double iconXxs = 12;
  static const double iconXs = 16;

  /// Chevron glyph height inside an [iconXs] frame ("View trip details ›").
  static const double chevronGlyph = 10;
  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double iconLg = 32;
  static const double iconXl = 48;

  // ── Avatars ──
  static const double avatarSm = 32;
  static const double avatarMd = 40;

  /// Rider photo beside name and rating (design: 51, hugs the text column).
  static const double avatarRider = 51;
  static const double avatarLg = 56;
  static const double avatarXl = 96;

  /// Edit-photo badge on an avatar.
  static const double avatarBadge = 40;

  /// Profile header photo (design: 124, white ring of [borderThick]).
  static const double avatarProfile = 124;

  /// A star on the rating bar (Rate Rider).
  static const double ratingStar = 36;

  /// Part of the profile photo that sits over the dark header.
  static const double profileAvatarOverlap = 76;

  /// White rounded box around a tile's leading icon or logo (`AppIconBox`'s default).
  static const double menuIconBox = 48;

  /// Smaller [menuIconBox]: settings menu rows (glyph: [iconMd]).
  static const double menuIconBoxSm = 40;

  /// Gray square around a menu row's trailing chevron.
  static const double menuChevronBox = 28;

  // ── Components (M3 defaults) ──
  /// The one button height used app-wide (`AppButton` + Material buttons); a
  /// minimum, larger text can make a button taller.
  static const double buttonHeight = 52;

  /// Round action slot in the chat composer (attach / send).
  static const double composerAction = 40;
  static const double inputHeight = 52; // design: text fields

  /// One line of field text (`AppTextStyles.input`: 14 px text on a 20 px line).
  static const double inputTextLine = 20;

  /// Leading / trailing icon inside a text field.
  static const double fieldIcon = iconSm;
  static const double otpBoxHeight = 56;

  /// Height of the typing cursor drawn in the active OTP box.
  static const double otpCursorHeight = 24;
  static const double appBarHeight = 64;

  /// App bar of a dashboard tab: title only, no back button, so just one
  /// title line (24) plus 12 above and below.
  static const double tabAppBarHeight = 48;

  /// Largest text scale of an app bar action ("Filter"): what still fits
  /// [tabAppBarHeight].
  static const double appBarActionMaxTextScale = 2;

  /// LUX logo in the bottom nav (its pill is part of the image).
  static const double navLogoHeight = 40;

  /// Bottom-nav tab icon: sized to sit with the [navLogoHeight] pill
  /// (24 dp looked undersized next to it).
  static const double navIcon = 28;
  static const double listTileHeight = 56;
  static const double listTileHeightLg = 72;
  static const double chipHeight = 40; // design: time slots

  /// Calendar day cell (selected = black rounded square).
  static const double calendarDay = 40;
  static const double fabSize = 56;

  /// Route timeline: stop dot diameter and connector width.
  static const double routeDot = 10;

  /// The location pin's height (its width follows the image's aspect ratio).
  static const double mapMarker = iconLg;

  /// The pickup / drop-off dots on every map (16 × 16).
  static const double mapStopMarker = iconXs;

  /// Driver's car on the map (its length; the image is about half as wide).
  static const double mapDriverMarker = iconXl;

  /// Widest a map label chip gets before its text is cut off.
  static const double mapLabelMaxWidth = 150;

  /// Route line on maps, in logical pixels (the maps SDK takes an int).
  static const int mapRouteWidth = 4;
  static const double routeLine = borderThin;
  static const double routeDash = 4; // dashed connector: dash / gap
  static const double routeDashGap = 3;
  static const double statusDot = 6;

  /// Logo at the top of auth screens.
  static const double authLogo = 84;

  /// Welcome intro artwork (362 × 215): scales to the screen width.
  static const double welcomeIntroAspectRatio = 362 / 215;

  /// Splash icon: matches the native splash (924 px launcher icon as @4x).
  static const double splashLogo = 231;

  /// Dialog artwork width (e.g. the signed-out-elsewhere illustration).
  static const double dialogIllustration = 160;

  /// Empty-state illustration box.
  static const double emptyStateImage = 240;

  /// Soft yellow circle behind badge artwork (Rate Rider, chat empty state).
  static const double softCircle = 116;

  /// Chat empty-state icon inside [softCircle].
  static const double emptyChatIcon = 55;

  /// A chat bubble is at most this share of the screen width.
  static const double chatBubbleWidthFactor = 0.75;

  /// A chat image's width; its height follows the image (portrait default).
  static const double chatImageWidth = 220;
  static const double chatImageDefaultAspectRatio = 3 / 4;

  /// Largest pinch-zoom of the full-screen image viewer.
  static const double imageViewerMaxScale = 4;

  /// Document image card (design: Vehicle Details "Choose Image" box).
  static const double imageUploadTileHeight = 112;

  /// Round box behind the camera icon in an empty image card.
  static const double imageUploadIconBox = 36;

  /// Dashed border of an empty image card: dash / gap.
  static const double uploadDash = 6;
  static const double uploadDashGap = 4;
  static const double vehicleThumbWidth = 120; // design: trip card car image
  static const double vehicleThumbHeight = 80;

  /// Earnings banner: black card height, and the artwork that sits on its
  /// bottom-right and rises a little above it (design: 120 card; art cut to
  /// 132 so the gap under the title stays small; image 651 × 504).
  static const double earningsBannerHeight = 120;
  static const double earningsBannerArtHeight = 132;
  static const double earningsBannerArtAspectRatio = 651 / 504;

  /// Largest share of the banner's width the artwork takes; on narrow screens
  /// it shrinks (same ratio) so the text keeps the room.
  static const double earningsBannerArtMaxFactor = 0.35;

  /// Narrow screens: the car image and the fare each take at most this share
  /// of the vehicle row, so the vehicle name keeps room.
  static const double vehicleRowSideFactor = 0.3;
  static const double vehicleCardImageWidthFactor =
      0.55; // design: Choose your Ride car image

  /// Trip details route map (design: 362 × 193).
  static const double tripMapAspectRatio = 362 / 193;

  /// Home map (design: 345 × 265).
  static const double homeMapAspectRatio = 345 / 265;

  /// Checkbox box (design: rounded square, inner fill when checked).
  static const double checkbox = iconMd;

  /// Round icon button (close / back): the minimum touch target.
  static const double circleButton = 44;

  /// Toast: ✕ tap area and its (smaller, quieter) glyph.
  static const Size toastCloseSize = Size.square(iconMd);
  static const double toastCloseGlyph = 12;

  /// Dialog icon badge: outer circle, inner ring, icon.
  static const double dialogBadge = 96;
  static const double dialogBadgeInner = 40;

  /// Modal sheet drag handle (Material 3 size, 32 × 4).
  static const double bottomSheetDragHandleWidth = 32;
  static const double bottomSheetDragHandleHeight = 4;

  /// Draggable sheet handle (design: black bar, 134 × 4).
  static const double draggableSheetHandleWidth = 134;
  static const double draggableSheetHandleHeight = 4;

  /// Draggable sheets over a map (fractions of the space they slide in):
  /// collapsed peek, resting size, fully open.
  static const double draggableSheetMin = 0.3;
  static const double draggableSheetInitial = 0.7;
  static const double draggableSheetMax = 1;

  /// Time-left bar of a ride offer.
  static const double offerTimeBarHeight = 4;
  static const double progressIndicatorSm = 16;
  static const double progressIndicatorMd = 24;
  static const double progressIndicatorLg = 48;
  static const double progressIndicatorXl = 88;

  /// Ring thickness of the [progressIndicatorXl] loader.
  static const double progressStrokeXl = 3;

  /// Logo inside the loading overlay's ring.
  static const double loadingOverlayLogo = 56;

  // ── Carousel ──

  /// Width of a carousel page, as a fraction of the carousel: the rest shows
  /// the edge of the next card.
  static const double carouselPageFraction = 0.9;

  // ── Borders ──
  static const double borderHairline = 0.5;
  static const double borderThin = 1;
  static const double borderThick = 2;
  static const double dividerThickness = 1;

  /// Focus ring / selected outline.
  static const double focusOutline = 2;

  // ── Content widths ──

  /// Max width of readable content (forms, text) on tablets / large screens.
  static const double maxContentWidth = 600;
  static const double maxDialogWidth = 560;

  /// Blur sigma behind blocking overlays ([AppLoadingOverlay]) and the
  /// frosted strip behind [AppBottomNavBar].
  static const double backdropBlur = 6;

  /// `AppDetailRow` value: the share of the row it can always use, even
  /// beside a long label. Beside a short label it gets all the free space.
  static const double detailRowValueMinFraction = 0.4;
}
