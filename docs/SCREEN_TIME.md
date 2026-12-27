# Screen Time

## The two versions

| | Full | Lite |
|---|---|---|
| Run | `flutter run --flavor Full` | `flutter run` or `flutter run --flavor Lite` |
| Measuring | iOS counts, Apogee shows estimates (≈) and the exact panel | minutes typed in once a day |
| Limits and closed times | iOS closes the chosen apps | budgets without blocking |
| Needs | Family Controls capability | nothing special |

Both come from the same target. The build configurations ending in `-Full` compile with the flag `FULL`, use `Runner/Full.entitlements`
and embed four more extensions. In every other configuration these four are neither signed nor embedded.
The widgets (`ApogeeWidgets`) belong to both versions.
In the simulator the Full version uses a stand-in (`FakeScreenTime`), because iOS does not measure there.

## What you need for the Full version on your iPhone

1. A paid Apple Developer membership. Free accounts cannot be relied on for the Family Controls capability.
2. Your own identifier in `ios/Flutter/Identity.xcconfig` (one line). App, extensions and App Group follow from it.
3. In Xcode, open `ios/Runner.xcworkspace`, pick the scheme **Full**, and choose your team under *Signing & Capabilities* for `Runner`,
   `ApogeeWidgets`, `ScreenMonitor`, `ShieldLook`, `ShieldButtons` and `ScreenReport`. Xcode registers the identifiers, the App Group and
   Family Controls (Development).

### Before TestFlight or the App Store

The development capability is not enough. Apple has to approve **Family Controls (Distribution)**. Ask for it at
<https://developer.apple.com/contact/request/family-controls-distribution>, once for the app and once for **each** of the four extensions:

- `<your id>`
- `<your id>.ScreenMonitor`
- `<your id>.ShieldLook`
- `<your id>.ShieldButtons`
- `<your id>.ScreenReport`

Until then, ship Lite. The data model is the same, so people keep their groups and history when Full arrives.

## How it works

| Part | Job |
|---|---|
| `Runner/Native/ScreenTimeBridge.swift` | permission, app picker, registers what iOS should watch, passes |
| `ScreenMonitor` | is woken at thresholds and at the start and end of periods, writes samples, sets and clears shields |
| `ShieldLook` / `ShieldButtons` | the screen in front of a closed app and its two buttons |
| `ScreenReport` | exact minutes, drawn by iOS, cannot leave the extension |
| `Shared/ScreenShared.swift` | plan and state in the App Group, the one function that applies shields |
| `lib/app/screen_service.dart` | turns database and settings into a plan, imports samples |

**Estimates.** For each group iOS is asked to report when a total of 5, 10, 15 … 60, 70 … 120, 135 … 180, 210 … 360 minutes is reached
(28 thresholds, plus 50%, 80% and 100% of the limit). Apple documents no maximum for events per activity, so the ladder is kept short.
A report becomes a sample only if it is possible: never more minutes than the day has had, never faster than the clock.
Rejected samples stay in the database, marked.

**Activities.** iOS allows about 20 per app. Apogee uses at most 4 groups + 8 periods + 1 focus + 4 passes = 17.

**Every block ends.** The end is registered with iOS before a block is set. Each entry also carries its own end time, and every time an
extension runs, or a shield is shown, expired entries are dropped. *Remove all blocks now* opens everything immediately.

**Passes.** 5, 10 or 15 minutes of real use, measured by a threshold inside a one-hour interval. Three a day.

## Known limits, by Apple's design

- Apogee never learns which apps are in a group and cannot count how often an app is opened.
- Estimates move in steps of at least five minutes and can arrive late. iOS sometimes reports thresholds too early or twice.
- Before iOS 17.4, changing a limit during the day restarts counting. Apogee adds the known minutes by hand.
- "I need it" cannot open Apogee directly. It leaves a notification. If notifications are off, open Apogee within ten minutes and the
  pause is waiting.
- None of this can be tested in the simulator. See the checklist in the final report.
