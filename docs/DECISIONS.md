# Decisions

Choices made where the brief was open, newest last.

1. **Material import.** Flutter 3.50 moved Material to the `material_ui` package; `package:flutter/material.dart` is deprecated, so the app uses `material_ui`.
2. **One schema file.** `schema/schema.json` generates the Dart entities, the Drift tables and the TypeScript types. The two sides cannot drift apart, and a test fails if generated files are stale.
3. **Instants are UTC epoch milliseconds, days are strings, clock times are minutes from midnight.** Plans are therefore "floating": a 09:00 block stays at 09:00 when the user travels.
4. **Undo = change journal.** Each command stores before/after images of the rows it touched in `AppliedOperation`. Undo restores the images and writes reversing ledger entries. One mechanism covers phone undo, laptop undo, AI import and idempotent retries.
5. **Localisation is source-string based** (`tr('Save')`) with a generated catalogue, ICU plurals and a test that fails on missing entries. Same approach on the phone and the dashboard, so one format serves both.
6. **Method channels, no Pigeon.** The native surface is small and each channel has one Dart wrapper with a fake.
7. **Only the iPhone 17 Pro simulator is used**, as instructed. Small and large iPhone layouts are checked with rendered widget tests at those sizes instead of extra simulators.
8. **Pairing codes are compared, not typed.** Both screens show the same six digits and the phone decides. Nothing has to be entered, and a code read over a shoulder is worthless without a tap on the phone.
9. **`localhost` counts as an allowed host.** It can only reach the server from the same device. It is what the simulator and tests use.
10. **One offline mechanism.** Every edit of the dashboard goes through a queue that is normally flushed at once. Task and plan edits may wait for a sleeping phone; anything else asks to wake it.
11. **Health switch hides records, not consequences.** With the switch off, imported nights and workouts never leave the phone. A habit that was completed by one is still shown as completed, because the habit is the user's own.
12. **Area colours never carry meaning alone in charts.** A check with a colour-blindness validator showed eight friendly hues cannot be told apart safely. Charts use two validated colours (`chart1`, `chart2`) and write area names next to bars.
13. **Work and private time.** Auto-plan keeps tasks of a work area inside work hours and tasks of other areas outside. Tasks without an area may go anywhere.
14. **A restored or wiped phone needs a tap on the phone**, asked from the laptop through `phone-requests`.
15. **Alarms.** AlarmKit weekly alarms in a stable week, dated alarms for 14 days while a shift plan moves the time. Below iOS 26 or without permission the wake-up is a notification with a 28 second sound, and the screen says it can be silenced.
16. **Wake check.** Stopping the alarm opens a small sum or the morning routine. Unanswered, it rings again after five minutes, twice at most, so it always ends.
17. **Notification buttons work without opening the app.** They start a short background isolate that runs the same command on the same database. The app notices the foreign write on its return.
18. **"Ignored" is measured by what happened.** iOS does not report swiped-away notifications, so a reminder counts as ignored when its habit, routine or check-in was not done that day.
19. **Background audio** is declared only for the focus sounds the user switches on. It is not used to keep the server alive.
20. **Portrait only** on the phone.
21. **All drawings are code.** `tool/gen_art.py` holds every shape once and writes it for the phone (`art.gen.dart`) and the dashboard (`art.gen.json`).
22. **One celebration per moment.** Events within 280 ms are combined. The biggest one gets the full-screen sequence (1.8 s, a tap skips it), the rest follow in a small banner that does not block anything. Nothing plays over a running routine, the wake check, launch or landing.
23. **The theme in use is the equipped shop item**, not a separate setting, so undo and backup keep them together.
24. **One target, two versions.** `Full` and `Lite` are build configurations of the same Runner target. Lite is the default (`flutter run`), because it signs with any account. The extensions are left out of Lite by excluding their products from embedding.
25. **Notices at 50% and 80% come from the extension**, outside the daily reminder maximum, because the app is not running then. They are sent only when reminders are on.
26. **A pass counts use, not the clock**, inside one hour at most. Three a day over all groups.
27. **Limits start after the first seven days and move one step a week.** "Stay here" is an equal choice and asks again a week later.
28. **"Remove all blocks now" also switches the blocks off**, so nothing closes again a minute later. Measuring goes on.
29. **Auto-plan on the laptop leaves the inbox alone**, exactly like on the phone. Unsorted ideas are not commitments. The planner says so when nothing can be placed.
30. **Routines are edited as a draft with Save**, everything else on the laptop applies at once. A half-moved routine would otherwise change tomorrow morning's plan on the phone.
31. **The chart library loads only with the Insights Lab**, so the first page stays small on a phone-served connection.
32. **The welcome writes everything in one command** at the end (`setup.finish`), then shows the real plan of tomorrow, not a mock-up. Going back undoes that command, so changed answers never leave doubles.
33. **Skipping the welcome still asks for the age**, because sleep limits depend on it. Everything else gets a default.
34. **Gradual introduction** hides rows on the Me tab until their day, never a feature somebody asked for in the welcome. Direct links always work, and one switch shows everything.
35. **Mission Control dims itself** after 40 seconds without touch and moves its text every 30 seconds, so an OLED screen can stay on for hours. A pairing request wakes it.
36. **"Delete everything" also ends Mission Control**, forgets every browser and compacts the database file, so deleted rows do not remain in free pages.
37. **Face ID always falls back to the passcode**, and a phone whose passcode was removed opens the app, so nobody is ever locked out. A short look at the control centre covers the content but does not lock.
38. **Facts compare finished days only**, and morning energy only with sleep, because the rest of the day comes after it.
39. **Quality is held by tests, not by one look:** every main screen is opened with double-size text, right to left, and checked for named 44 pt targets; text colours are checked for AA; 5,000 tasks have time limits. The narrow bars of the nights chart are the one exception, because "Log a night" reaches the same days with full-size buttons.
40. **`e2e/simulator.spec.ts` drives the real app.** It needs somebody to allow the browser and to leave the app, so it is run by hand and not part of `check.sh`.
41. **Rules react to things that happen in Apogee, never to a clock.** iOS wakes no app for a clock time, so a timed rule would be a promise Apogee cannot keep. A rule's action is an ordinary command with its own undo entry. Chains end after three rules, one rule runs ten times a day at most, and skipped runs are logged too.
42. **Rules are built on the laptop and controlled on the phone.** Me, Automations lists them in plain words with a switch and the log.
43. **Calendar files are copies.** Importing the same `.ics` twice adds nothing new. All-day entries are listed but not imported, because they would block a whole day of planning.
44. **The printable week uses the print dialog of the browser**, which also saves a PDF. No PDF library is needed.
45. **Widgets read a snapshot, they never open the database.** The app works out today and tomorrow ahead of time. A habit tapped on a widget waits in the App Group and becomes a normal command when the app next runs, for the day it was tapped, and never twice. After two days without the app, the widgets say so instead of showing old plans.
46. **With the Face ID lock on, widgets and the Lock Screen timer show numbers, never titles.**
47. **The Live Activity opens the timer, it has no buttons of its own.** iOS counts by itself and shows "Time is up" when the end has passed, so nothing has to run in the background.
48. **The app icon comes from `design/icon.svg`** through `tool/gen_icon.mjs`, for the phone and the dashboard.
49. **The website is plain files without a build step.** It uses the app's own drawings and tokens, so both always look the same. Scrolling is the climb: every module docks when its feature is told, and the altitude counts the same 100 to 2,800 km as the app.
50. **The website promises only what exists.** It says "coming soon" for the App Store and Google Play, without links, and that Mission Control is not encrypted. The link to the source appears only when the repository is public.
51. **The Focus Wall runs without the phone.** The laptop keeps the session with its real times and sends its state with `focus.sync`. A state can be sent twice without harm, a list of button presses could not. Routines stay on the phone.
52. **When both sides changed a session**, a finish beats a pause and the earlier of two finishes counts. Two different sessions at the same time are never merged: the person chooses. A session that is set aside loses its minutes and XP.
53. **A late session belongs to the day it began.** A closed day gets its altitude, kept count and quests worked out again. Rules only react when the session ended within the last five minutes.
54. **"Allow once" stays "allow once".** Such a browser keeps the timer in the open tab only, and the phone asks for a new code when Mission Control starts again.
55. **Breaks live on the wall only.** Nothing is recorded for them. A break starts when at least half of the planned time was focus.
56. **The five tabs and the Bridge stay.** A version with three tabs and tools that were off by default (branch `feature/clarity-redesign`) was tried and rejected: it looked like a hobby, not like a control station. Tutorials explain the station instead of hiding it.
57. **Everything is visible from the first day.** Modules no longer appear one by one over ten days. Today offers one practice a day instead.
58. **Fixes kept from that version:** Start runs the timer in one tap, a finished task leads to the next priority, "Just 5 minutes", "I'm stuck", new tasks are visible on Today at once ("Also today", "Inbox"), and social media is named next to Screen time.
59. **The usual focus length is the last one chosen** (setting `focusMin`). A task with a shorter estimate gets the shorter time.
60. **Tutorials live in one file**, `design/tutorials.json`, for both screens. A step names an element and the command that finishes it. Tests fail when either is gone, or when a main feature has no tutorial.
61. **Practices never touch real data.** The phone runs the real screens on a second database in memory, without notifications or alarms. The laptop answers itself from `practice.gen.json`, so no request leaves the browser except "this practice is done".
62. **At most one offer a day, phone and laptop together, once per practice**, never on the first day by a page and never during a session or a routine. The card on Today is the exception: it may start on day one.
63. **No change to the database tables.** Settings the three-tab version wrote are ignored, and its reminders and widgets open the matching tab.
64. **Ten methods became part of what was there, not new tabs.** Frog, first action, if-then plan and shutdown live in the Morning launch, the big card and the Evening landing. The season lives with the goals, the urge check with Screen time.
65. **A frog is one of the priorities**, one a day, and only the newest unfinished one is kept. It pays 35 XP and 15 extra coins. More XP made ranks come too early in the economy simulation, so the rest of the reward is coins.
66. **Apogee asks for a first action only when a task starts or becomes a priority**, only when its name hides one, once per task, and always with a way past. The rule works on words and length, on the phone and the laptop alike.
67. **The Comeback mission appears only after an empty day that followed at least one good day.** One small habit or task is enough. The older three-day mission is now called "Streak repair".
68. **The Evening landing closes the day, the work shutdown closes work.** They stay two rituals; the work page leads to the landing.
69. **A season is twelve weeks from Monday, with one to three goals.** The weekly score counts the planned tasks and habits of those goals. From 80% a week is strong, and six strong weeks earn the season beacon. Ending early costs nothing.
70. **The limit counts tasks that were begun, not tasks that wait**, is off until somebody sets it, and never forbids: "Start anyway" is always there.
71. **The urge check cannot see an app being opened in Lite**, so there it is a button the person presses. In Full it is also part of the pass for a closed app. The answers stay on the phone: Mission Control refuses to read or write them.
72. **Database version 2 only adds** columns and two tables. Before the upgrade the old file is copied next to the database (`.v1`).
73. **Practice data can let days go by** (`practice.wait`), because some things show up only on the next day. It starts in the past, so it always ends today.
74. **Android is one version, named Lite like on the iPhone.** Apple Health and closing apps stay on the iPhone, by the user's decision: many Android watches do not write to Google's Health Connect, and blockers on Android need permissions Google Play may refuse. Their rows are hidden. Everything else is the same Dart code.
75. **The Android words live in `assets/i18n/en.android.json`**, only for sentences that differ. A test fails when a new sentence names the iPhone without an Android version.
76. **The Android alarm is an alarm clock of the system** with a page over the lock screen. It is kept in storage that is readable before the first unlock, so it survives a restart at night. It stops by itself after ten minutes.
77. **Notifications belong to the alarm access on Android**, because an alarm nobody can see cannot be stopped.
78. **Android reads the same `.caf` sounds** with a small decoder (`Sounds.kt`), so there is no second copy. Loops have no gap.
79. **No Android backup.** Copying data to a Google account or a new phone is switched off, because Apogee promises no cloud. The export is the way to move.
80. **Android was checked on one emulator** (Android 17, read-only copy of an existing one), with the user's permission. The rule about the iPhone 17 Pro simulator still holds for iOS.
81. **Android screen time asks the system instead of being told.** Apogee reads the usage events of the last seven days whenever it opens and adds them up in `UsageMeter`. Only growth is stored, and a change of apps never touches earlier days. Samples keep the source `ladder`, so there is no new database value.
82. **Which apps are in a group never enters the database on Android.** The system side keeps it, so no export and no laptop sees it. After a restore the group asks for its apps again.
83. **Android widgets are plain RemoteViews** drawn from the same snapshot as on the iPhone. They use the system font, because home screens do not load fonts of an app. They redraw at the next change without waking the phone, up to ten minutes late without the alarm permission.
84. **The website names every feature.** What only iOS has carries a * that is explained at the end of the page. Store texts and pictures are written per store later and leave out what that store's version cannot do.
