# Customer app: changes needed

Issues found in `customer_lux_enroute` while building the driver app. The driver project never edits the customer code; this list is handed to the customer team, who fix it there.

## Open

| # | Found | What | Where (customer) | Fix / driver reference | Status |
|---|---|---|---|---|---|
| 1 | 2026-12-11 | A white strip shows behind the system navigation handle on in-app web pages (Terms, Privacy): the page stops above it | `lib/core/widgets/web_view/app_web_view_screen.dart` | Pass `safeBottom: false` to its `AppScaffold`, as the driver screen does | open |
| 2 | 2026-12-12 | A scrollable `AppScaffold` body stops above the gesture handle, leaving an empty band (every form/detail screen) | `lib/core/widgets/app_scaffold.dart` | Scroll view pads `bottomInset` itself; body `SafeArea` bottom only for non-scrollable bodies without `bottomAction`; `bottomAction` wrapped in its own bottom `SafeArea` (driver `app_scaffold.dart`) | Open |
