# Decisions

Choices made where the brief was open, newest last.

1. **Material import.** Flutter 3.50 moved Material to the `material_ui` package; `package:flutter/material.dart` is deprecated, so the app uses `material_ui`.
2. **One schema file.** `schema/schema.json` generates the Dart entities, the Drift tables and the TypeScript types. The two sides cannot drift apart, and a test fails if generated files are stale.
3. **Instants are UTC epoch milliseconds, days are strings, clock times are minutes from midnight.** Plans are therefore "floating": a 09:00 block stays at 09:00 when the user travels.
4. **Undo = change journal.** Each command stores before/after images of the rows it touched in `AppliedOperation`. Undo restores the images and writes reversing ledger entries. One mechanism covers phone undo, laptop undo, AI import and idempotent retries.
5. **Localisation is source-string based** (`tr('Save')`) with a generated catalogue, ICU plurals and a test that fails on missing entries. Same approach on the phone and the dashboard, so one format serves both.
6. **Method channels, no Pigeon.** The native surface is small and each channel has one Dart wrapper with a fake.
7. **Only the iPhone 17 Pro simulator is used**, as instructed. Small and large iPhone layouts are checked with rendered widget tests at those sizes instead of extra simulators.
