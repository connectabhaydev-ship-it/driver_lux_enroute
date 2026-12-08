# Settings plan

- **Goal:** Settings tab from the design: dark header (photo, name, email from the stored session), menu cards, Delete Account and Logout with confirm dialogs.
- **Files:** `features/settings` (screen, header, menu tile, `SettingsCubit`, `DeleteAccountCubit`), `LogoutCubit` in `auth`.
- **Done:** Driver Details with profile update (`PUT /api/driver`: name, photo, email/phone change).
- **Done:** Vehicle Details edit (sign-up screen in edit mode; `PUT /api/driver` with only the changed vehicle fields, new images uploaded first).
- **Open:** Disclaimer, Terms and Conditions screens.
