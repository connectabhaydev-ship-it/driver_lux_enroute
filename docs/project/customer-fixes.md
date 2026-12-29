# Customer app: changes needed

Issues found in `customer_lux_enroute` while building the driver app. The driver project never edits the customer code; this list is handed to the customer team, who fix it there.

## Open

| # | Found | What | Where (customer) | Fix / driver reference | Status |
|---|---|---|---|---|---|
| 1 | 2026-12-22 | Rules have no backup-location rule | `docs/project/rules.md` | Add the "Backups" section (store in `~/Documents/backups/`, never in `~/AndroidStudioProjects/`); driver `docs/project/rules.md` → Backups | Open |
| 2 | 2026-12-29 | Rules have no "Form validation errors" section | `docs/project/rules.md` | Add the section (errors under the field, never a toast); driver `docs/project/rules.md` → Form validation errors, `core/widgets/text_fields/inline_error.dart` | Open |
