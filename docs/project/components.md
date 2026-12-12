# Components catalog

Every shared UI component in `lib/core/widgets/` (import `core/widgets/widgets.dart`). **Check this list before building UI**: reuse or extend, never duplicate (rules → "Reuse first"). Feature-specific widgets live in their feature.

| Component | Use for |
|---|---|
| `AppButton` (`.primary` / `.destructive` / `.secondary` / `.success`) | All buttons: pill, one height `AppSizes.buttonHeight` (52 dp, no override; grows only for larger text), label 14/500 (`AppTextStyles.button`), 20 dp icon, loading, disabled |
| `AppCircleButton` (`.close` / `.back`) | Round icon buttons (44 dp, gradient + neumorphic shadow): dialog ✕, back; `semanticLabel` doubles as the tooltip |
| `AppLoadingIndicator` (`.page`) | Every spinner: `small` / `medium` / `large` / `extraLarge` (overlay ring); optional `trackColor` |
| `MeasureSize` | Reading a child's laid-out size (`onChange`), e.g. to cap a `DraggableScrollableSheet` at its content height |
| `PressableContainer` | Making any custom item tappable (press effect; `pressedScale: PressableContainer.noScale` to turn the shrink off; `tooltip:` for icon-only items) |
| `CustomFormField` | Base text field (no built-in title); `hint:` takes a widget instead of `hintText`; `suffix:` takes a widget (e.g. a "Change" link or the chat send button); `fillColor:` overrides the gray fill (white chat composer) — use `readOnly` (not `enabled: false`) so it stays tappable; `EmailField` / `PhoneField` pass `readOnly` / `suffix` through; `bordered: false` drops the borders and fill when a container draws them (chat composer); `borderRadius:` swaps the pill corners (`AppRadius.inputMultiline` for a feedback box); no `maxLength` → capped at `AppConstants.fieldMaxLength` (200) with no counter, an explicit `maxLength` shows its counter unless `showCounter: false` (chat composer); when focused it stays `AppSpacing.keyboardGap` above the keyboard (so does `OtpField`) |
| `AnimatedHintField` | Search-style field whose placeholder rotates (slide up + fade); cycles only while empty and unfocused; `readOnly` + `onTap` for a tap-to-open field (Home drop-off) |
| `FieldTitle` | Title above a field, with the gap below (fields never carry titles) |
| `FieldIcon` (`.leading` / `.trailing`) | Icon inside a field from an asset path: 20px, grey, 16 from the edge (`AppSpacing.inputHorizontal`), 8 to the text; `onTap` for a tappable icon; `tint: false` keeps a full-colour asset's own colours |
| `FieldSuffixLink` | Text action at the end of a field ("Change"), black by default (`color:` to override); pass as `suffix` |
| `NameField`, `EmailField`, `PasswordField` (`.confirm`; `toggleKey:` per field when a screen has several), `PhoneField` (country prefix: screen owns `country` notifier, send `country.value.fullNumber(text)`) | Specialised fields |
| `UrlLauncherUtils.open` (`core/utils`) | Open Terms / Privacy / any external link |
| `CurrencyUtils.format` (`core/utils`) | Fares: `80, USD` → `$80` (decimals only when needed) |
| `AppSelectField` | Tap-to-choose field (date/time, hours, lists); `autovalidateMode: always` after a submit so the error clears on pick |
| `OtpField` | One-time code boxes |
| `ResendCodeTimer` | "Resend code in 00:30" countdown → "Resend code" link |
| `AppSegmentedControl<T>` | Equal-width options, one selected (Upcoming/Past, Pickup ↔ Hourly) |
| `AppChip` | Selectable small option (time slots, earnings weeks); as wide as its label; selected = yellow. Several in a horizontal `SingleChildScrollView` row (`hGapSmd` between) |
| `AppCheckbox` | Checkbox with optional label (`captionRelaxed` 12/400/18; no press-scale) |
| `AppTextLink`, `AppRichTextLink` | Text links ("Forgot password?"); text + link ("Don't have an account? Sign Up"); `trailing:` for an arrow ("View trip details ›"). Cancel / reject on a screen: `color: colors.error, style: AppTextStyles.button`, centred under the primary button (never `AppButton.destructive`) |
| `AppMap` + `AppMapMarker` (`core/widgets/maps`) | Every map (Google Maps): pickup/drop-off pins (yellow/black marker images), black route line, fits them in view; `padding:` for overlays; `onCameraIdle` for a centre-pin picker; `onFocus:` adds `MapFocusButton` (bottom-right, centres on the driver); `recenter()` (via `GlobalKey<AppMapState>`, with `MapFocusButton.recenter`) fits the route and all markers. A marker's `motion` (`snap` pins; `follow` / `settle` for the car) glides it at ~10 FPS (`AppMotion.mapMarkerFrame`) with one `Ticker` that stops when idle; jumps > 500 m and reduce-motion snap, and after a long silence the car settles. `rotation` turns it flat (null keeps the last heading). The camera refits only when the fixed pins or the route's end change, never for the car. A moved `snap` pin is drawn again under a new native id (the id includes its point); the car keeps its id. The route polyline keeps its id. `recenter()` fits again. Takes `GeoPoint`s, never package types |
| `RouteDot`, `RouteDashedLine` | Pickup (yellow) / drop-off (black) dot and the dashed yellow connector (used by `RouteStops` and the Choose Locations fields) |
| `RouteStops` | Pickup → drop-off timeline (yellow → black dots, dashed yellow connector), `onDark` for dark screens; `accentCaptions` + `divided` for trip cards |
| `RouteCard` | Bordered card around `RouteStops` with PICKUP / DROP-OFF (pickup only when no drop-off); `onCard: true` = white inside another card, else light gray. Used by `TripRouteBox` and Choose Ride |
| `AppRatingBar` (`core/widgets/rating`) | Row of tappable stars (`value`, `onChanged`, `max` 5); keys `common_ratingBar_starButton_<n>`. Tinted `star.svg` (tertiary filled, outlineVariant empty). Rate Rider |
| `RideSummaryCard` | A ride in a list: `RouteCard`, pickup time, optional status line, `trailing` and full-width `footer` (e.g. Reject / Accept); tappable with `onTap`. Upcoming Rides, Earnings, History |
| `RideAmountText` | A ride card's bold amount (`RideSummaryCard` trailing) |
| `AppStatusLabel` + `AppTone` | Small dot + Caption Medium (12/500) status text: trip statuses via `TripStatusX.tone`: pending = `warning` (yellow), assigned = `neutral` (gray), completed = `success` (green), cancelled = `error` (red), `warning` (yellow) = needs attention; `style:` for a larger label (trip details) |
| `AppMoreMenu` + `AppMenuItem` | ⋮ button opening a small menu (`MenuAnchor`);  hovered/focused row is a black pill. Default key `common_moreMenu_moreButton` |
| `AppInfoBanner` | Tinted notice box with title + message ("Driver assignment pending") |
| `AppAvatar` | Rounded-square profile photo (`imageUrl` or local `filePath`), `default_avatar` on yellow fallback, `onEdit` → edit badge (or custom `badge`) |
| `AvatarEditBadge` | Edit-photo badge (`edit_avatar` on a soft yellow circle, tooltip, `common_avatar_editButton`) used by `AppAvatar` |
| `AppTile` (pill = places, 14/500 title + 14/400 gray subtitle / card; `leadingSize:` for a bigger leading box; `minHeight:` → `listTileHeightLg` 72 on Home; `onLongPress:`; `titleBadge:` small badge after the title ("Default" card); `footer:` widget under the subtitle) | Places, menu rows, payment methods, help options |
| `AppDetailRow` (`label` grey start · `value` end, uses the space the label leaves, then wraps; `emphasized:` for a larger value) | Read-only "label · value" lines (Ride Summary trip details) |
| `AppImageUploadTile` (`core/widgets/tiles`) | Document / photo card: dashed "Choose Image · Tap to upload" box when empty, the image (`imagePath` local or `imageUrl`) when set; tap = pick (empty). Tapping a filled card toggles a dark overlay with a bin button (`onDelete` required, `deleteKey`), the same on every screen. Title is a `FieldTitle` above it (Vehicle Details) |
| `AppIconBox` | White rounded box (border + card shadow) around an icon or logo: profile menu icons, card logos; `height:` for a wide box, `elevated: false` for no shadow (trip card car image), `circle: true` for a round box (Pickup date icon), `glowColor:` for the yellow-glow settings icon (`size: AppSizes.settingsIconBox`) |
| `AppDialog` / `BaseDialogService.confirm` | Confirmation dialogs; `AppDialog.choose` for two options (returns `AppDialogResult?`; `ringedIcon:` for a single-circle badge); tones `destructive` (red), `neutral` (gray), `accent` (yellow badge, black button); `onConfirm:` runs the action with a spinner on the main button, then closes; `dismissible: false` makes it blocking (no ✕, back and outside tap ignored); `AppDialogFrame` is the same shell (✕, badge, title, message) around custom content such as a form, with `AppDialogBadge` for its icon (`compact: true` for a lot of content: title and message pinned beside the ✕, no badge, narrower sides); the cancel link is yellow with the `accent` tone |
| `ImageSourceDialog.show` | Camera / gallery choice (used by `BaseFilePickerService.pickImage`) |
| `UpdateAvailableDialog.show` | "New Update Available": Update Now (`true`) / Update Later; `message:` (server text), `force:` (blocking: no ✕ / Update Later / back / outside tap), `onUpdate:`. Shown by `AppUpdateGate` |
| `AppLoadingOverlay` (`.show` → hide callback) / `AppLoadingOverlayListener<B, S>` | Blocking full-screen loader (blur + white card, app logo in a yellow ring, "Please wait"); back button and taps blocked. Use the listener to drive it from bloc state |
| `AppToast` (via `alertService.showSuccessMessage` / `showErrorMessage` / `showAlert`) | Toasts: white outlined card (max 360) with a rounded 4 dp tone bar on the start side (success green, error red, info yellow), bold title + gray message; swipe or ✕ to dismiss, hold to pause. Never build it directly |
| `AppCalendar` (`core/widgets/calendar`) | Inline month calendar from the design: ‹ month › header, Mon-first weekday names, other-month days gray, selected day black square; `firstDate` / `lastDate`; state held by the screen's bloc |
| `showDatePicker` | Dialog date picker, themed by `CustomDatePickerTheme`. No package. |
| `EntranceAnimation`, `AppAnimatedSwitcher` (`core/motion`) | Entrance and state-change animations |
| `SkeletonSwitcher` (`core/motion`) | Swaps a separate skeleton (placeholder list) for the content without a flash; `.sliver` inside a `CustomScrollView`. `skeletonize(loading:)` uses it. `EntranceAnimation` skips its entrance after a skeleton |
| `LoadingDots` (`core/motion`) | Three pulsing dots in place of a value that is loading (Earnings total), in the value's own text style; not a skeleton over the card |
| `TypewriterText` (`core/motion`) | Text typed in once, character by character, no layout jump (Home greeting) |
| `CountUpText` (`core/motion`) | Number counts up to its value, then animates between values (Earnings banner total) |
| `VerticalTextCycler` (`core/motion`) | Texts that slide up one after another on a loop (rotating hints); pauses offstage, static with reduce motion |
| `AppToneBadge` | Small fully rounded tone-tinted label (light tone fill + border, `labelSmall` text in `tone.textColor`, dark on yellow; `filled: true` → solid tone fill, text in `tone.onColor`); optional `leading` glyph (rider rating star): "Default" on the default payment card (filled) |
| `AppDraggableSheet` (`core/widgets/bottom_sheets`) | Sheet over a map: large handle (`AppSheetHandle`, 134 × 4) pinned while the content scrolls, snaps to `AppSizes.draggableSheetInitial`, opens only to its content, `onExtentChanged` to float buttons above it. Pass the content below the handle, without a leading gap (the handle has its own) |
| `AppSheetHandle` (`core/widgets/bottom_sheets`) | The large handle of `AppDraggableSheet` only, with its own gaps (`height`). Modal sheets use the theme's small handle (32 × 4) |
| `AppRadio` (`core/widgets/radio_buttons`) | Display-only radio circle (black dot when selected) for a selectable row's trailing; the row handles the tap |
| `AppOptionSheet.show<T>` + `AppOption` (`core/widgets/bottom_sheets`) | Short list of options in a modal sheet (title, selected bold; a long list scrolls under the title); returns the value. Used by the hours picker |
| `CountryPickerSheet.show` (`core/widgets/bottom_sheets`) | Searchable country list from `CountryPhones` (`core/constants`); opened by `PhoneField` |
| `AppScaffold` | Screen shell: padding, optional scroll, pinned bottom action, bottom nav; `background` (full bleed behind the bars), `overlayStyle`, `safeTop`, `safeBottom: false` + `extendBody` (content under a frosted nav and the floating ride card: a scrollable body ends with the bottom inset, any other pads its own list by `context.bottomInset`), `centered` (body centred vertically, still scrolls). Padded, it owns the gap under the app bar: never start the body with a `vGap…`. Scrollable with no `bottomAction`, it adds `AppSpacing.keyboardGap` at the end while the keyboard is open |
| `AppSystemUi` | System bar styles (`light`/`dark`, transparent status + navigation bars); use instead of `SystemUiOverlayStyle.light/dark` |
| `AppBottomNavBar` | Floating black bottom bar: optional `leading` logo (LUX image, pill included), icon-only tabs (active white, others dimmed); frosted (blurred, translucent) strip around it, host sets `extendBody` |
| `AppAppBar` | Screen app bar: back circle, title (+ optional `subtitle` line, e.g. Chat), actions (⋮, +, "Edit"); `centerTitle` for tab screens (48 high instead of 64, no back button) |
| `ChatUnreadBadge` (chat feature) | Solid yellow unread count; nothing at 0 (inbox rows, Settings "Messages") |
| `AppSoftCircle` | Soft yellow circle (accent at badge tint) behind badge artwork / an icon: Rate Rider, chat empty state |
| `AppScreenHeader` | Screen title + gray subtitle ("Welcome back" / "Sign in to …"). The only place title/subtitle styles live: never restyle them per screen. `textAlign: center`, `gap`, `titleKey` / `subtitleKey` for success screens |
| `AppEmptyState` | Illustration + title + message + optional action ("No upcoming rides"); centred in the space left (rules → "Empty states") |
| `SliverEmptyFill` | Puts an `AppEmptyState` in a `CustomScrollView`, filling the space left (`bottom:` keeps the nav bar clear) so it's centred |
| `PageNotFoundScreen` | Shown by the router for an unknown location (`errorBuilder`): message + "Go Back", or "Back to Home" ("Back to login" when signed out) when there is no previous screen. Never opened directly |
| `AppWebViewScreen` | In-app web page: `context.push(AppWebViewScreen.routeName, extra: WebPageArgs(title, url, isPdf))`. Backend static pages: `context.push(StaticPageScreen.routeName, extra: StaticPage.x)` (`features/static_pages`). Loader, error + retry (HTTP errors too), back steps through page history, non-web links open outside |
| `ImageViewerScreen` | Full-screen photo, pinch zoom, app bar with only the back button: `context.push(ImageViewerScreen.routeName, extra: ImageViewerArgs(path: url))`; keeps `UniversalImage`'s disk cache |
| `AppDividerText` | "OR" / "or continue with" separators (with or without lines) |
| `AppSectionCard` | Light-gray rounded box with a hairline border grouping card content (earnings transaction card; customer `TripSection` look) |
| `SkeletonSwitcher(fade: false)` | Swap at once when the skeleton can't match the content's layout (reversed chat list) |
| `UniversalImage`, `CommonDivider` | Images from any source; divider |
| `WordFitText` | Text that wraps between words but shrinks a word too wide for its space (vehicle names) instead of splitting it |
