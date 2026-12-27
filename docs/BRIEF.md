<!-- The original brief, unchanged. CLAUDE.md and DECISIONS.md explain how it was applied. -->

# Build prompt: Apogee

You are building **Apogee** (working name), a complete iPhone app that helps people organize their life and get more done: tasks, goals, routines, sleep, habits, focus and lost social-media time, held together by a game.

Its signature feature is **Mission Control**: the phone starts a local web server, and any laptop on the same network opens a full desktop workspace on the phone's live data. No cloud, no account, no install on the laptop.

## 0. How to work

- Run from start to finish without stopping for approval. When something is ambiguous, choose the sensible option, log it in `docs/DECISIONS.md` and continue. I test at the end and report issues.
- If the folder has no git repo, create one. Commit after every finished step, with analyze and tests passing. Never push.
- First write `CLAUDE.md` (rules, architecture, commands) and `PROGRESS.md` (a checklist of every item in section 15). Update `PROGRESS.md` with each commit. If your context resets, read both files and resume from the first unchecked item.
- Check current official docs before using a package or Apple API. Do not trust memory for versions or signatures. Pin what you use.
- Items are marked **[Core]** or **[Plus]**. Finish and test every Core item before starting Plus. If you cannot finish everything, a complete Core is the right result. Never leave a visible button, tab or screen that does nothing.
- Never fake success. If something cannot be tested here (for example, Screen Time on a real iPhone), say so in the final report.
- Build for any user. No personal data, names or routines hard-coded. Demo data exists only in a debug-only seeder.

## 1. Product principles

1. **Planning takes under 3 minutes a day.** An organizer that needs constant maintenance has failed.
2. **Phone = capture and do. Laptop = plan, analyze and design.** Do not cram desktop features into the phone, or reduce the desktop to a stretched phone screen.
3. **Real progress drives the game.** No reward for opening the app, tapping around or creating tasks.
4. **A bad day must be survivable.** Setbacks have consequences, but never wipe weeks of effort.
5. **The app must not become another time sink.** No infinite feeds, no random paid-style loot, no notification spam.
6. **Private by default.** Data stays on the phone. No analytics SDK, no third-party network calls.
7. **Honest numbers.** Estimates are labelled as estimates. Small samples never produce confident claims.

## 2. Stack

**Phone app**
- Flutter (current stable), Dart, iOS 17+. iPhone only in this build. Keep platform code behind Dart interfaces so Android can be added later.
- Riverpod for state, go_router for navigation, Drift (SQLite) for storage on a background isolate.
- `shelf` + router + WebSocket packages for the server.
- Swift for Screen Time extensions, AlarmKit, widgets and Live Activity, using Pigeon or method channels.
- HealthKit, read only: sleep, workouts, steps.

**Mission Control web app** (`/web_dashboard`)
- React, TypeScript (strict), Vite, TanStack Query, Zustand for UI state, dnd-kit for drag and drop, one well-maintained chart library.
- Built to static files, copied to Flutter assets by `tool/build_dashboard.sh`, and served by the phone. Commit the build output so the Flutter app runs without Node.
- Everything bundled: fonts, icons, scripts. It must work on a network with no internet.
- List every built asset directory in `pubspec.yaml`. Flutter does not include subfolders automatically.

**Structure**
```
lib/
  core/         design system, motion, time, errors
  domain/       pure Dart: entities, engines, rules (no Flutter imports)
  data/         Drift tables, DAOs, repositories
  features/     today, tasks, goals, habits, routines, sleep, screentime,
                focus, reading, training, work, review, game, settings
  server/       HTTP, WebSocket, auth, pairing, static files
  platform/     interfaces + iOS implementations + fakes
web_dashboard/
ios/            Runner + extensions
```

**Single source of truth:** the phone UI and the server call the same repositories and the same domain commands. The server never writes to the database by its own route, so completing a task from the laptop gives exactly the same XP, streak and animation as completing it on the phone.

## 3. Data rules

- UUID ids. Every mutable row has `createdAt`, `updatedAt`, `revision` and `deletedAt` (soft delete, 30-day trash).
- Timestamps in UTC, plus a separate **logical day** (`YYYY-MM-DD`). The logical day starts at a user-set hour, default 04:00, so finishing something at 01:00 counts for the evening it belongs to. Handle time zone travel and daylight-saving changes, with tests.
- **Reward ledger:** XP, coins and streak changes are append-only ledger entries with a unique `sourceKey` (for example `habit:{id}:{logicalDay}`). The same action can never pay twice, whether it comes from a tap, a Health import or a laptop retry. Undoing an action writes a reversing entry.
- Schema migrations from version 1, with migration tests.
- Export and import everything as one JSON file. Tasks and habits also export as CSV.

Main entities: Area, Goal, Milestone, Project, Task, Subtask, TimeBlock, Habit, HabitLog, Routine, RoutineStep, RoutineRun, SleepPlan, SleepLog, FocusSession, ScreenGroup, ScreenSample, Book, ReadingSession, WorkSession, CheckIn, Review, LedgerEntry, Quest, StationModule, ShopItem, PairedBrowser, AppliedOperation.

## 4. Phone features

Five tabs: **Today, Plan, Focus, Station, Me.** A persistent "+" opens quick capture from anywhere.

### 4.1 Today [Core]
- The screen answers one question: *what now?* A large "Now" card shows the current block, routine step or suggested next task, with one main action.
- Below it: the day's timeline, up to **3 priorities**, habits due, remaining social-media budget and the companion.
- **Morning launch** (about 60 seconds): last night's sleep, energy from 1 to 5, choose 3 priorities, accept or adjust the suggested plan.
- **Evening landing** (about 90 seconds): what got done, decide the fate of what did not, one line of reflection, tomorrow's first task, start wind-down.
- **Low-power day:** one tap switches everything to its minimum version (for example "read 20 pages" becomes "read 1 page"). It protects the streak and pays reduced XP. Limit: 2 per week.

### 4.2 Tasks and planning [Core]
- Fields: title, notes, area, project, priority, estimate, energy needed, due date, scheduled time, recurrence, subtasks, tags, dependencies ("blocked by").
- Quick capture with natural language parsed **on the device**: `Send report tomorrow 3pm 45m #work !high`. Show the parsed parts as editable chips before saving. Write at least 60 parser tests.
- Views: Inbox, Today, Upcoming, Projects, Someday.
- Recurrence: daily, chosen weekdays, monthly, every N days, and "N days after completion".
- **Capacity check:** compare estimated work with real free time. If the day is overbooked, say by how much and suggest what to move.
- **Estimate learning:** after 5 or more timed tasks in an area, show the user's real factor ("work tasks take you about 1.4× your estimate") and offer to apply it.
- **Stuck-task rule:** after 3 postponements, ask the user to split it, schedule it, move it to Someday or delete it.
- **Auto-plan:** a deterministic, tested scheduler that fills free slots by due date, priority, energy match, dependencies and buffers. It always shows a preview with a short reason for each placement, and never moves locked blocks.

### 4.3 Goals [Core]
Area → Goal → Milestones → Projects, habits and tasks. Each goal has a "why", a measurable target, a deadline and a pace indicator (ahead, on pace, behind) with the calculation visible. Suggest at most 3 active goals.

### 4.4 Routines [Core]
- Builder for morning, evening, work start, work shutdown and custom routines. Each step has a duration, an optional timer, and can be optional or linked to a habit.
- Start from a clock time, after waking, before bed, or manually.
- **Routine player:** full screen, one step at a time, progress ring, next-step preview, skip, +1 minute, haptics and optional voice. It keeps correct time when backgrounded or killed, using stored timestamps and not a running counter.
- Each routine has a full and a short version. If the user starts late, offer the version that still fits.
- Six editable templates.

### 4.5 Sleep [Core]
- The user sets a wake time and target duration. The app calculates bedtime and wind-down start. Separate free-day schedule, with a warning when it differs from workdays by more than 1 hour.
- **Shift plan:** to change a schedule, move by about 15 minutes every 2 days until the target is reached. If the user misses 2 nights, hold the current step.
- **Alarms:** AlarmKit on iOS 26+ (needs `NSAlarmKitUsageDescription` and user permission; there is no special entitlement). On older versions, fall back to notifications and state clearly that they can be silenced by Silent mode or Focus.
- Optional wake check: after dismissing the alarm, complete a small action within 5 minutes (short puzzle, or start the morning routine).
- Import sleep from Health when allowed, otherwise two-tap manual logging. Never overwrite manual data.
- Show duration, schedule consistency, 14-day average and shortfall.
- **Safety:** never reward sleeping less than 7 hours for adults or 8 for users aged 13 to 17, and never suggest plans below that. No diagnosis. If the user reports persistent poor sleep, suggest seeing a doctor once, without nagging.

### 4.6 Habits [Core]
- Types: yes/no, count, duration, and "avoid". Schedules: daily, chosen days, or X times per week.
- Each habit has a cue ("after coffee"), a normal target and a **minimum version**.
- Ready-made kits for Sport, Reading, Work, Study, Water, Tidy and Mindfulness.
- **Habit strength** from 0 to 100: rises with completions, falls gently with misses. It is shown next to the streak, so one miss is visibly not the end.
- **Adaptive targets:** below 50% success over 14 days, suggest a smaller target. Above 90% over 21 days, suggest a small increase. Always a suggestion, never automatic.
- Start with at most 3 habits. Suggest adding another when existing ones are stable.

**Dedicated modules**
- **Sport:** weekly target, manual logging, Health workout import. Match duplicates by source id and overlapping time. One workout never counts twice.
- **Reading:** library with status, page or percentage progress, reading timer, pages per hour, projected finish date, notes and quotes.
- **Work:** sessions by project, deep versus shallow, daily shutdown, weekly hours, with a warning when work moves into the wind-down window.

### 4.7 Focus [Core]
- Presets 25/5, 50/10, 90/20, custom, and a count-up stopwatch. Attached to a task, book or project.
- Before starting: "What will be finished at the end?" After: done, partly or not done, plus an optional distraction count.
- Survives app kill and phone restart. Live Activity with the remaining time **[Plus]**.
- When Screen Time is enabled, selected apps are blocked during the session.
- Soft generated soundscapes: rain, brown noise, engine hum. Generate them yourself or use properly licensed audio, and record the source.

### 4.8 Reviews and insights [Core]
- Weekly review, about 5 minutes: wins, misses, time by area, time reclaimed, one thing to change, next week's focus.
- Insights use the user's own data, for example "you complete 2.1× more priorities on days with 7+ hours of sleep". Require at least 14 days of data and 5 days in each compared group. Show the sample size and say "linked with", never "caused by".

### 4.9 Widgets [Plus]
Today, Next Action, Habits and Streak widgets for Home and Lock Screen, with interactive habit completion where iOS supports it.

## 5. Lost time: social media

Apple's limits shape this feature. Design around them and do not try to bypass them:

- The app **cannot read exact usage minutes**. The `DeviceActivityReport` extension can display exact figures inside the app, but cannot send them to the app, the database or the server.
- Chosen apps are **opaque tokens**. The app never learns their names.
- iOS does **not** report when an app is opened, so do not build an "opens per day" counter.
- An app and its extensions can monitor about 20 activities, and an interval cannot be shorter than 15 minutes.
- Screen Time requires the Family Controls capability. Development builds can use the development entitlement. **TestFlight and App Store need Apple's approval of Family Controls (Distribution), requested for the app and for each extension.**

### 5.1 Design [Core]
- The user creates **groups** with FamilyActivityPicker and names each one ("Instagram", "Short videos"). Limit: 4 groups.
- **Estimated minutes:** a DeviceActivityMonitor extension registers a ladder of usage thresholds (every 5 minutes at first, wider steps later). Each threshold reached writes a sample to the App Group. The app imports those samples and shows them with "≈". Check documented limits on event counts before choosing the ladder.
- Reject impossible samples, such as 60 minutes of usage 10 minutes after the day began. Threshold events are known to misfire. Handle duplicated and out-of-order events.
- **Exact minutes** appear in a panel rendered by the report extension, labelled "Exact, shown by iOS". Mission Control only gets the estimates and says so.
- **Baseline week:** 7 days of observation, no limits, no judgement. Then propose a gradual reduction of about 10 to 15% per week toward the user's goal.
- **Budget:** daily limit per group, notifications at 50% and 80%, then a shield.
- **Shield:** calm custom screen. "Close" or "I need it". The second sends a notification that opens the app for a 10-second breathing pause, a reason, and a 5, 10 or 15 minute pass. Limit: 3 passes a day. Time the pass by a usage threshold inside a valid-length interval.
- **Blocked periods:** wind-down, first 30 minutes after waking, focus sessions, custom.
- **Swap suggestions:** at the limit, offer one real alternative of similar length: continue the current book, a 5-minute task, a short walk.
- **Reclaimed time:** baseline minus current use, never negative, turned into something concrete ("4h 20m this week, about 130 pages at your pace").
- Clear explanation before the permission request, and a one-tap way to remove all shields. Every shield must have a guaranteed end, even if the app is never opened again. Users must never be locked out of their apps.

### 5.2 Fallbacks [Core]
- `ScreenTimeProvider` interface with iOS, manual and fake implementations. The simulator uses the fake.
- **Two build schemes:** `Full` (Screen Time extensions and entitlements) and `Lite` (none of them, so it signs without the capability and can go to TestFlight before approval). In Lite, the feature becomes manual logging: the user copies totals from iOS Settings once a day.
- Everything else must work the same without Screen Time permission.

## 6. Mission Control: the local server

This is the headline feature. Give it the most care.

### 6.1 Behaviour [Core]
1. The user taps **Launch Mission Control**. The server starts and the phone shows a large address such as `http://192.168.1.23:8090`, plus a QR code for tablets.
2. The laptop opens the address and shows a 6-digit code.
3. The phone shows the same code with the browser and system name: **Allow once**, **Trust this browser**, or **Deny**. Nothing to type.
4. The dashboard opens with a short docking animation on both screens.

- Edits appear on the other device in under 300 ms on a normal network, through WebSocket.
- **iOS suspends background apps, and a permanent background server is not supported.** So Mission Control is a foreground mode: the phone keeps its screen awake, shows a dim, burn-in-safe "Mission Control active" screen with connected browsers and live activity, and asks the user to plug in if the battery is low. Do not use silent audio, fake location or similar tricks to stay alive.
- When the app leaves the foreground, finish requests in progress, close the listener cleanly, and reopen it on return with the same port. The laptop shows "Phone is asleep, open Apogee to reconnect" and reconnects automatically.
- **Offline queue:** while disconnected, the dashboard stays readable and task or plan edits are queued with a visible count. On reconnection they replay in order. Each operation has an id stored in `AppliedOperation`, so a retry never applies twice. If the same field changed on both sides, show both values and let the user choose.
- Browser storage belongs to one address. If the phone's IP changed, the old queue is not visible at the new address, so warn before closing the tab with unsent changes and offer them as a downloadable file.
- Persist data in the browser only for trusted browsers. "Allow once" keeps it in memory only.

**Connection help:** detect no Wi-Fi, denied Local Network permission, busy port (try the next one) and changed IP. Explain that guest, school or hotel Wi-Fi often blocks devices from seeing each other, and guide the user to connect the laptop to the **iPhone's Personal Hotspot**. Choose the correct address when several network interfaces exist.

Add `NSLocalNetworkUsageDescription`, plus Bonjour entries if used. The numeric address is always the primary one.

### 6.2 Security [Core]
The connection is plain HTTP, because browsers do not trust a certificate generated by a phone. Be honest about it and reduce the risk:
- Server off by default. Auto-stop after 30 minutes without activity (configurable).
- Before the first launch: "Use this on networks you trust. Others on the same network could potentially read the traffic." Never claim that it is encrypted.
- No data, not even names or counts, before approval on the phone.
- Random 256-bit session tokens, stored hashed on the phone, in an `HttpOnly`, `SameSite=Strict` cookie. Sessions can be listed and revoked.
- Pairing codes expire after 60 seconds, 5 attempts per minute, one pending request at a time.
- Validate the `Host` header against the phone's current addresses, and `Origin` on every write and WebSocket upgrade. This blocks DNS rebinding and requests from other websites. No CORS headers.
- Strict Content-Security-Policy, input validation, body size limits, path traversal protection. Render user text as text, never as HTML.
- Journal text and check-in notes are hidden from the laptop by default, with a switch on the phone.
- Deleting everything and restoring a backup require confirmation on the phone.

**Browser trap:** a page at `http://192.168.x.x` is not a secure context. Service workers, `crypto.subtle`, `crypto.randomUUID`, the async clipboard API and web notifications may be unavailable, although they work on `localhost`. Do not depend on them, provide fallbacks, and test through the LAN address too.

### 6.3 API [Core]
Versioned REST under `/api/v1` plus one WebSocket at `/api/v1/live`. Define schemas once and generate or verify TypeScript types from them, so the two sides cannot drift apart. Include `revision` on updates and return 409 on conflict. Consistent error format. Document it in `docs/API.md`.

### 6.4 Desktop workspace
Dense, fast, keyboard-first, for screens from 1100 px. Tablets get a simplified layout. Under 700 px, suggest using the phone app.

**[Core]**
1. **Bridge:** overview of today, week, goals, sleep, reclaimed time and station.
2. **Week Planner:** 7-day calendar grid. Drag tasks from a backlog onto the week, resize, duplicate, lock. Auto-plan preview beside the current plan. Sleep, routines and work hours in the background. Live capacity bar per day.
3. **Task Workbench:** table and kanban, multi-select, bulk edit, inline edit, filters, saved views, paste many lines to create many tasks.
4. **Routine Studio:** timeline editor for routines, with a live "wake at 6:30, ready by 7:25" calculation when any step changes.
5. **Insights Lab:** year heatmaps, trends, time by area, planned versus actual, and an explorer where the user picks any two measures. It follows the honesty rules in 4.8.
6. **Command palette** (Cmd/Ctrl+K), shortcuts for every main action, a shortcut sheet on `?`, and undo for the last 20 actions.
7. **AI plan import:** a "Copy prompt for AI" button gives the user a prompt with the JSON format. They paste the AI's answer back. The app validates it, shows a clear preview of what will be created, and imports it as one undoable action. No API key, no network call from the app.

**[Plus]**
8. **Goal Map:** visual tree and timeline of goals, milestones and dependencies, draggable.
9. **Rule Builder:** simple automations, such as "when I finish the morning routine, start a 50-minute focus session". Fixed list of triggers and actions, a dry-run preview, loop protection, and a run log. Rules run on the phone and must respect iOS background limits.
10. **Focus Wall:** full-screen focus timer on the laptop, synced with the phone.
11. **Review Workshop:** weekly and monthly review with charts and next-week planning side by side.
12. **Station Designer:** arrange and decorate the station with drag and drop.
13. ICS import and export, and a printable weekly plan.

## 7. The game

**World:** the user runs a small orbital station. Discipline raises its orbit, and distraction makes it drift. The world is flat, modern illustration: calm and warm, not neon sci-fi, not pixel art, not an RPG interface.

Keep all world names in one content file, so the theme can be renamed without touching logic.

### 7.1 Core loop [Core]
- **XP** is permanent and only goes up (except when undoing an action). It gives levels and ranks: Cadet, Pilot, Navigator, Engineer, Commander, Captain, Admiral, each with 3 divisions.
- **Altitude** goes up and down, and represents recent consistency. Good days raise it, missed commitments lower it slowly. Maximum loss is 5% in one day, and it never drops below the last milestone reached.
- **Coins** buy things in the shop.

Starting values, all in one `economy.dart` file:

| Action | XP |
|---|---|
| Priority task done | 30 |
| Other task | 5 to 20 by estimate |
| Habit, normal / minimum | 15 / 6 |
| Routine, full / short | 25 / 12 |
| Focus, per 5 completed minutes | 3 |
| Sleep within 30 min of plan and target duration met | 25 |
| Under the social budget | 20 |
| Weekly review | 60 |

- Daily caps: 10 non-priority tasks, 4 hours of focus. Tasks created and completed within 2 minutes give 1 XP, so fake tasks are pointless.
- Write a simulation test over 180 days with five profiles: steady, average, weekend-only, burst-then-quit and cheater. Tune until the average user reaches Navigator in 6 to 8 weeks, the cheater gains less than the steady user, and someone returning after 2 weeks away can recover within a week.

### 7.2 Streaks [Core]
- A day counts when the user reaches their own minimum: at least 1 priority or 2 habits. One increment per logical day, enforced by the ledger.
- One **shield** earned per 7 days, 2 stored at most, used automatically and announced kindly.
- After a break: a 3-day **comeback mission** restores half of the lost streak. The longest streak is always kept.

### 7.3 Quests and bosses [Core]
- 3 daily quests and 1 weekly quest, generated from the user's own data and goals. Achievable, never contradicting the plan, and never asking for less sleep or excessive exercise.
- **The Drift**, weekly boss: its health comes from the user's baseline social-media minutes, and every reclaimed minute damages it. Users without Screen Time face **The Backlog**, damaged by finishing old tasks.
- **Expeditions:** every goal becomes a journey with a visible map, and milestones are its stops.
- 40 or more achievements, with a few hidden ones.

### 7.4 Station and companion [Core]
- Modules match life areas: Sleep Pod, Gym Bay, Library, Work Deck, Focus Dome, Comms Tower (social media), Greenhouse (habits). Each has 5 visual levels that rise with real activity in that area. A neglected module dims but is never destroyed.
- **Juno**, a small maintenance robot drawn in code. States: idle, happy, focused, sleepy, worried, celebrating. It comments on real situations in one short sentence. At least 120 lines, no repeats within 7 days. It is never sarcastic, guilt-tripping or needy. It can be muted.

### 7.5 Shop [Core]
- Coins only. No real money, no random boxes.
- App themes, station decorations, Juno outfits, soundscapes, and one-day XP boosts (maximum one a week).
- **Real-life rewards** created by the user with their own price, such as "cinema night, 400 coins".
- Social-media time is never for sale.

## 8. Notifications [Core]

- One planner decides everything: priority, quiet hours, a daily maximum (default 6, alarms excluded), and merging of close reminders.
- iOS keeps only 64 pending local notifications, so schedule a rolling window and refill it whenever the app opens or data changes.
- Action buttons: Done, Snooze 10 minutes, Minimum version.
- If the user ignores the same reminder 5 times, offer to move or remove it.
- Nothing during sleep hours or focus sessions except alarms.

## 9. Onboarding [Core]

Under 4 minutes, skippable, with a visible result:
1. What do you want to change? (choose up to 3)
2. Wake time and work or study hours
3. One goal and up to 3 habits, with suggestions
4. Age range: under 13 not supported; 13 to 17 uses the teen sleep limits
5. A preview of tomorrow, built from the answers

Ask for each permission only when the feature that needs it is first used, with a plain explanation. Introduce advanced features gradually over the first 10 days, with a "Show everything now" switch. Offer the Mission Control tour on day 2.

## 10. Design

- Modern, flat and simple, with generous spacing, large clear type and one strong action per screen. It must feel like a finished commercial product, not a prototype, and not a generic template with purple gradients, glass panels or glowing borders.
- Default theme:
  - Dark: background `#0F1422`, surface `#1A2133`, text `#F2F4F8`
  - Light: background `#F7F5F0`, surface `#FFFFFF`, text `#182033`
  - Primary: warm signal orange `#FF8A4C`, with dark text on it
  - Calm and sleep: `#7FA8D9`. Success: `#5CC8A1`. Warning: `#F2C14E`.
- Build a semantic token system first. No raw colours in widgets. Share the tokens with the dashboard by generating both from one JSON file.
- Before building screens, create a debug **Design Gallery** with all components in both themes. Take screenshots, critique them honestly and improve them before continuing.
- Useful, friendly empty states. Skeletons only where loading is really visible.
- Dynamic Type, VoiceOver labels, 44 pt targets, AA contrast, and never colour alone.
- All text in localization files. English first, with layouts ready for French and for right-to-left Arabic.
- Original app icon drawn in code: a small station on a rising orbit. Check it at small size.

## 11. Motion and sound [Core]

**Nothing may change abruptly.** Every value, list item, card, tab and state change is animated.
- One motion file with shared durations and springs. Quick feedback 120 to 180 ms, transitions 250 to 350 ms, celebrations up to 1.8 s and skippable by tapping.
- Numbers count, rings fill, completed tasks settle and collapse, and list items move to their new position.
- Special, high-quality sequences: day complete, streak increase, level up, rank up, module upgrade, boss defeated, Mission Control docking. Build them from several layers with good timing, anticipation and follow-through. A scaling icon with confetti is not enough.
- Queue celebrations so they never overlap. If several happen together, combine them.
- Haptics matched to importance. Short original sounds, with a mute setting that also respects Silent mode.
- Honour Reduce Motion. 60 fps minimum, no jank with 5,000 tasks. Profile it.

## 12. Privacy and safety [Core]

- Optional Face ID lock. "Delete everything" really deletes everything, including App Group files, alarms, notifications and shields.
- Health data never leaves the phone, except to an approved browser when the user turns on its own switch, off by default.
- Never shame the user. If check-ins show low energy for 7 days in a row, suggest a lighter week and talking to someone they trust, once.
- No medical claims.

## 13. Testing

- **Domain:** recurrence, logical day, time zones and daylight saving, scheduler, parser, streaks, ledger, sleep shift, screen-time samples, economy simulation. Aim for 90% coverage of `domain/`.
- **Database:** migrations, export then import gives identical data.
- **Server:** authentication on every route (one test lists all routes and fails if any is unprotected by mistake), Host and Origin checks, rate limits, path traversal, revoked sessions, duplicate operations, conflicts.
- **Widget and integration:** onboarding, plan a day, complete a habit, run a routine, focus survives a restart.
- **End to end:** run the app in the iOS simulator, start Mission Control and drive the dashboard with Playwright. The simulator shares the Mac's network. Test through `localhost` **and** the Mac's LAN address. Cover pairing, drag to schedule, bulk edit, live sync in both directions, disconnect and replay.
- **Visual:** take screenshots of every main screen on a small and a large iPhone, in both themes, and the dashboard at 1280 and 1920 px. Look at them, fix what is wrong, and save them in `docs/screenshots/`.

## 14. Known mistakes to avoid

- Streak or XP counted twice when Health imports a workout already logged by hand.
- Timers that rely on a running counter and lose time in the background.
- Dashboard features that work on `localhost` and break on the real LAN address.
- Server left running, or port still taken, after backgrounding.
- Shields that stay active forever after an error.
- A mostly empty first screen for new users.
- Plain, sudden value changes and cheap-looking celebrations.
- Dashboard files missing from the release build.

## 15. Order of work

1. Project, `CLAUDE.md`, `PROGRESS.md`, tokens, motion system, Design Gallery
2. Domain engines and database, with tests
3. Server skeleton, pairing, WebSocket, and a minimal dashboard showing live tasks. Do this early, because it is the riskiest part.
4. Today, tasks, quick capture, goals
5. Habits, routines and player, focus
6. Sleep, alarms, notification planner
7. Reading, sport, work, Health import
8. Game: ledger, streaks, quests, station, Juno, shop, celebrations
9. Screen Time: provider interface, fake and manual versions, then Swift extensions and both schemes
10. Mission Control Core workspaces 1 to 7, offline queue
11. Onboarding, reviews, insights, settings, export, privacy
12. Core quality pass: full tests, screenshots, performance, accessibility, security
13. Plus items: widgets, Live Activity, dashboard items 8 to 13
14. Final pass, documentation, final report

## 16. Done means

- Every Core item works end to end, `flutter analyze` and the TypeScript build are clean, and all tests pass.
- Both schemes compile. A release build contains the dashboard and serves it with no internet.
- `README.md` explains step by step how to run it on my own iPhone: signing, choosing Full or Lite, permissions, and opening Mission Control.
- `docs/SCREEN_TIME.md` explains the development capability, how to request distribution approval for the app and each extension, and what must be tested on a real iPhone.
- The final report is short: what was built, main decisions, what is unverified or not working, and a 15-step checklist for me to test by hand, including Screen Time, alarms and Mission Control on a real iPhone and laptop.

Start now with step 1 and continue through to the final report.
