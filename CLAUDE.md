# Apogee: rules for whoever works here

iPhone and Android app (Flutter) that organises a life through a calm space-station game. **Mission Control** = the phone serves a
desktop web workspace (`web_dashboard/`) on the local network. No cloud, no account, no analytics.

**Look and structure:** Apogee is a control station, not a to-do list with three buttons. Five tabs on the phone (Today, Plan, Focus,
Station, Me), the Bridge and every workspace on the laptop, and the station names stay (`docs/WORDS.md`). Do not hide or simplify them
to explain them: the tutorials explain. The method is Capture, Morning launch (up to three priorities, one of them the frog), Focus, Evening landing, Weekly review, inside a
12-week season.

If your context was reset: read this file, then `PROGRESS.md`, then `docs/DECISIONS.md`; continue at the first unchecked item.

## Hard rules
- Never push. Commit after each finished step with `tool/check.sh` passing. Update `PROGRESS.md` in the same commit.
- Never fake success. Untestable things (real Screen Time, real alarms) are listed in the final report.
- `lib/domain`, `lib/data`, `lib/server` must not import Flutter. `domain` imports nothing but `dart:` + `meta`/`collection`/`timezone`.
- **Every mutation goes through `AppCommands` (`lib/data/commands/`)**, from phone UI and server alike. Never write tables directly from a feature or a route.
- Rewards only via the ledger (`RewardService`), always with a stable `sourceKey`.
- UTC epoch ms for instants, `YYYY-MM-DD` logical day strings for days, minutes from midnight for clock times.
- No raw colours, durations or curves in widgets: use `context.c`, `Space`, `Motion`.
- No raw user-facing strings: `tr('English source')`; catalogue in `assets/i18n/en.json`, regenerate with `dart run tool/i18n.dart`.
- A sentence that names the iPhone, iOS or its settings also needs an entry in `assets/i18n/en.android.json`.
- Directional insets/alignments only (RTL ready). 44 pt targets. Never colour alone.
- Material lives in `package:material_ui/material_ui.dart`; `package:flutter/material.dart` is deprecated.
- A new feature needs a tutorial in `design/tutorials.json`; steps point at `Anchor('id')` on the phone and `data-tour` on the laptop.
- No visible control that does nothing. No shaming copy. No medical claims. Estimates are shown with "≈".
- Personal data never in code. Demo data only in `lib/data/dev/seeder.dart`, debug builds only.

## Generated files (do not edit by hand)
| Source | Command | Output |
|---|---|---|
| `design/tokens.json` | `dart run tool/gen_tokens.dart` | `lib/core/design/tokens.gen.dart`, `web_dashboard/src/theme/tokens.css`, `ios/ApogeeWidgets/Tokens.gen.swift`, `android/app/src/main/res/values*/tokens.xml` |
| `design/icon.svg` | `node tool/gen_icon.mjs` | app icons (iOS, Android), `web_dashboard/public/icon.svg` |
| `schema/schema.json` | `dart run tool/gen_schema.dart` | `lib/domain/entities/entities.gen.dart`, `lib/data/db/tables.gen.dart`, `web_dashboard/src/api/types.gen.ts` |
| `design/tutorials.json` | `dart run tool/gen_tutorials.dart`, then `dart run tool/i18n.dart` | `lib/domain/content/tutorials.gen.dart`, `web_dashboard/src/learn/tutorials.gen.json` |
| practice data of the laptop | `dart run tool/gen_practice.dart` | `web_dashboard/src/learn/practice.gen.json` |
| Drift | `dart run build_runner build` | `*.g.dart` |
| strings | `dart run tool/i18n.dart` | `assets/i18n/en.json`, `web_dashboard/src/i18n/en.json` |
| Lucide | `node tool/gen_widget_icons.mjs` | `android/app/src/main/res/drawable/ic_w_*.xml`, `WidgetIcons.gen.kt` |
| website art | `node tool/gen_website.mjs` | drawings inside `website/index.html`, `website/tokens.css`, fonts, icon |
| dashboard | `tool/build_dashboard.sh` | `assets/dashboard/` (committed) |

## Commands
- `tool/check.sh` : format check, analyze, tests, dashboard type-check
- `flutter run --flavor Lite` (simulator, free signing) / `--flavor Full` (Screen Time)
- `flutter build apk --flavor Lite` : Android (there is no Full on Android)
- `dart run tool/dev_server.dart` : whole backend on the Mac with auto-approval off by default (dashboard development, Playwright)

## Simulator
Only the iPhone 17 Pro simulator may be used (user instruction). Check other screen sizes with widget tests at those dimensions.
