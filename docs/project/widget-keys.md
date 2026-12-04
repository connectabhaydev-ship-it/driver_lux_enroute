# Widget keys (Appium)

Every widget a UI test needs to find, tap, type into or read has a stable `ValueKey<String>`. The naming, file format, rules and mapping generator are the same as in the Zippiee driver app. The keys are **declared per feature** but **collected in one place**, for both developers and QA.

| Piece | Where |
|---|---|
| **All keys, one folder** | `lib/core/widget_keys/` |
| Shared widgets' keys | `common_widget_keys.dart`: `CommonWidgetKeys`, values `common_…` |
| A feature's keys | `<feature>_widget_keys.dart`: `<Feature>WidgetKeys`, values `<feature>_…` (file name = the `lib/features/` folder; values in lowerCamelCase) |
| **One import (devs)** | `widget_keys.dart` barrel exports every file |
| **One file (QA)** | `docs/appium_keys_mapping.md` + `.xlsx`, generated from all keys classes by `python3 tool/generate_key_mapping.py`. **Never edit by hand.** |
| Rules check | `test/architecture/widget_keys_rules_test.dart`: unique across classes, naming, own-prefix only, file matches a feature folder, exported from the barrel, no inline keys, mapping up to date |
| Wiring check | `test/features/<f>/presentation/<f>_widget_keys_test.dart`: the keys are found on screen |
| Standing rule | `docs/project/rules.md` → "Appium widget keys" |

Why one folder with a file per feature: everything is in one place (developers browse one folder and use one import; QA's mapping is generated from that folder), each feature's keys stay separate (no 1,000+ line file, no merge conflicts), and keys stay `const`-usable.

## Naming

`<feature>_<screen>_<element><Type>`, lowerCamelCase parts joined by `_`:

| Kind | Example |
|---|---|
| Page root (every screen's `Scaffold`) | `SplashWidgetKeys.page` → `splash_splash_page` |
| Field / button / text | `AuthWidgetKeys.signInPhoneField` → `auth_signIn_phoneField` |
| Shared widget (default key) | `CommonWidgetKeys.backButton` → `common_shared_backButton` |
| List item: builder, stable id at the end | `BookingWidgetKeys.bookingCard(id)` → `booking_list_bookingCard_<id>` |

Type suffixes: `Page`, `Button`, `Field`, `Text`, `Card`, `Tile`, `Toggle`, `Checkbox`, `Tab`, `Image`, `Sheet`, `Dialog`, `List`.

## File format (read by the generator)

```dart
@immutable
abstract final class AuthWidgetKeys {
  const AuthWidgetKeys._();

  // ══ Feature: Auth

  // ── Screen: Sign in | lib/features/auth/presentation/screens/sign_in_screen.dart
  /// Page root | Scaffold | wait
  static const signInPage = ValueKey<String>('auth_signIn_page');

  /// "Continue" button | FilledButton | tap | added 2026-12-15
  static const signInContinueButton = ValueKey<String>('auth_signIn_continueButton');

  /// Booking card | PressableContainer | tap
  static ValueKey<String> bookingCard(String bookingId) =>
      ValueKey<String>('auth_history_bookingCard_$bookingId');

  // removed 2026-12-20: auth_signIn_oldButton (replaced by continueButton)
}
```

- Keys from the first rollout (2026-12-01) have no date. Later keys end with `| added YYYY-MM-DD`; renames add `, renamed from <old>`.
- Renaming or removing a key needs approval (Appium tests may use it), and leaves a `// removed` line.
- Wire keys with `key:` only, with no UI or behaviour change. Shared widgets set their `CommonWidgetKeys` value as the constructor default.

## New feature checklist (keys)

1. Create `lib/core/widget_keys/<feature>_widget_keys.dart` (`<Feature>WidgetKeys`, `@immutable abstract final`, `const <Feature>WidgetKeys._()`); the file name must match the `lib/features/<feature>` folder.
2. Export it from `lib/core/widget_keys/widget_keys.dart`.
3. Add `test/features/<f>/presentation/<f>_widget_keys_test.dart` (keys found on screen).
4. Run `python3 tool/generate_key_mapping.py` and commit the md/xlsx.

## Using keys in tests

- Flutter: `find.byKey(SplashWidgetKeys.page)`.
- Appium (Flutter integration driver): `{ using: 'key', value: 'splash_splash_page' }`.
