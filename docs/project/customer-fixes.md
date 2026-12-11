# Customer app: changes needed

Issues found in `customer_lux_enroute` while building the driver app. The driver project never edits the customer code; this list is handed to the customer team, who fix it there.

## Open

| # | Found | What | Where (customer) | Fix / driver reference | Status |
|---|---|---|---|---|---|
| 1 | 2026-12-11 | A white strip shows behind the system navigation handle on in-app web pages (Terms, Privacy): the page stops above it | `lib/core/widgets/web_view/app_web_view_screen.dart` | Pass `safeBottom: false` to its `AppScaffold`, as the driver screen does | open |
