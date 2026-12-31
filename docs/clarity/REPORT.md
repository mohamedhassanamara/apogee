# Clarity redesign: report

Branch `feature/clarity-redesign`. Nothing was pushed, merged or deployed.

**In one sentence:** Apogee used to show its features; now it shows one thing to do and a Start button, and the rest sits behind four steps: Capture, Choose, Do, Close.

## Before and after

| | Before | After |
|---|---|---|
| Today | <img src="before/phone/large-dark/today.png" width="220" alt="Today before"> | <img src="after/phone/large-dark/today.webp" width="220" alt="Today after"> |
| Plan | <img src="before/phone/large-dark/plan.png" width="220" alt="Plan before"> | <img src="after/phone/large-dark/plan-days.webp" width="220" alt="Plan after"> |
| Working on a task | <img src="before/phone/large-dark/focus.png" width="220" alt="Focus form before"> | <img src="after/phone/large-dark/session.webp" width="220" alt="Session after"> |
| End of the day | <img src="before/phone/large-dark/landing.png" width="220" alt="Evening landing before"> | <img src="after/phone/large-dark/close.webp" width="220" alt="Close the day after"> |
| Game and progress | <img src="before/phone/large-dark/station.png" width="220" alt="Station before"> | <img src="after/phone/large-dark/progress.webp" width="220" alt="Progress after"> |
| Laptop, first page | <img src="before/laptop/desktop-1280-light/bridge.png" width="420" alt="Bridge before"> | <img src="after/laptop/1280-light/plan.webp" width="420" alt="Plan after"> |
| Laptop, today | <img src="before/laptop/desktop-1280-light/planner.png" width="420" alt="Week planner before"> | <img src="after/laptop/1280-light/today.webp" width="420" alt="Today after"> |

All pictures, small and large, light and dark: [before](before), [after](after).

## Where things are now

| You look for | It is |
|---|---|
| Habits, Routines, Sleep, Social media limits, Reading, Sport, Work | Profile (round icon) → Tools. Off for new people, still on for you if they have data |
| Focus tab | Gone. Start opens the session at once |
| Morning launch, Evening landing, Low-power day | Choose your 3, Close the day, Easy day |
| Weekly review, insights, station, quests, shop, achievements | Progress |
| "Me" | Profile |
| Screen time | Social media limits |
| Bridge, Focus Wall on the laptop | Today |
| Task Workbench, Routine Studio, Insights Lab, Goal Map, Rule Builder, AI import, printing | Laptop → Tools |
| Distraction counter, altitude number, rank | Out of view. The data is kept |

The full list is in [INVENTORY.md](INVENTORY.md), the names in [WORDS.md](WORDS.md).

**Your data:** no database table changed. The new version writes a complete copy of the database before it changes a setting. The update was tested on months of sample data and on a copy of the database from your simulator.

## Taps and times

"Live" was done on the iPhone 17 Pro simulator with scripted taps. A person needs longer. "Counted" comes from the screens.

| Task | Before | After | Target |
|---|---|---|---|
| First real task finished after install | never led there | 41 s, live | under 5 min ✓ |
| Onboarding | 8 taps, ≈ 45 s | 8 taps, ≈ 31 s, live. Since then 2 more taps if you keep the reminder on | |
| Add a task | 2 taps + typing, then not visible on Today | 2 taps + typing; it says where the task went | ✓ |
| Start the current task | 2 taps and a form | 1 tap, live | ✓ |
| Choose the day | 3 taps, no clear place | 3 taps, ≈ 10 s, live | under 60 s ✓ |
| Close the day | about 7 taps, counted | about 4 taps, counted, not timed | under 60 s, likely |
| Limit a social app | not findable | Profile → Social media limits → Add, or by answering "My phone distracts me" | |
| Connect the laptop | 4 taps + address + 1 | 5 taps + address + 1 click, live | |
| Plan a week on the laptop | 1 click, then drag | opens there, drag | |

"Under 3 minutes a day organizing after a week" cannot be measured without people.

## Scores

From the last cold read by a reviewer who saw only pictures (clarity / usefulness / finish). The reviewer was an AI agent, not a person. Details: [CHECKS.md](CHECKS.md).

| 9 or more everywhere | Below 9, and why |
|---|---|
| Today, Choose your 3, Today on the laptop | **Session** 9/8/9, **Close** 9/8/8, **What changed** 9/8/8: small doubts, two fixed afterwards |
| | **End of the welcome** 8/7/7: reminder and text improved afterwards, not scored again |
| | **Inbox** 9/6/8: many tasks at once can only be sorted on the laptop |
| | **Progress** 8/7/7: the + button covers part of the station card |
| | **Plan on the laptop** 7/9/7: in a full week, long titles are cut |
| | **Social media limits** 7/4/7: see below |

**The weakest part today: social media limits in the Lite version.** You have to look up your minutes and type them in, and nothing is blocked. More design does not solve this. It needs the Full version, which needs a paid Apple Developer membership and Apple's approval.

The next weak point is **the second day**. The morning reminder is the only thing that brings someone back. It is now on in the plan, but a person can refuse it.

## Tutorials

16 on the phone, 10 on the laptop, all on sample data that never touches yours. Phone: Profile → Learn. Laptop: Learn, or the `?` key. A test fails when a feature has no tutorial or a step points at something that is gone.

## Website

Same folder (`website/`), same address and publishing. New story: the promise, the four steps with real screens, a field to try Capture, help for bad days, four short demos from the real practices, the laptop, a short feature list, privacy. All old pictures and names are replaced, and so is the picture for link previews. The app icon did not change. Nothing about your data changed, so the privacy text stays.

Lighthouse on mobile, local production build: 100 performance, 100 accessibility, 100 best practices, 100 SEO. Checked at 360, 768 and 1440 px, light and dark, with Reduce Motion and without JavaScript.

**To publish it:** merge this branch into `main` and push. If you never did it: GitHub → Settings → Pages → Source → "GitHub Actions". "Install from source" only appears when the repository is public. Until then the main button leads to a text without a next step.

## Tests

- 449 Dart tests, clean analyzer, clean TypeScript build
- 44 browser tests, on `localhost` and the network address, with every laptop tutorial
- Every phone tutorial from start to finish, and a check that nothing real changes
- 14 reference pictures of the main phone pages

## Not verified: please check on a real iPhone

1. **The new reminder question.** Accept the plan at the end of the welcome, allow notifications, and see whether the reminder arrives next morning. The last changes were tested by automatic tests only, not tapped live again.
2. **The update with your own data.** Export a backup first. Then check streak, XP, habits and tasks.
3. **Wake-up alarm** in Silent mode (iOS 26).
4. **Full version:** measuring and blocking apps. Never tested on a device.
5. **VoiceOver, a session on the Lock Screen, vibration and sounds.** Labels and large text are tested, listening to it is not.
6. **Mission Control** from a real phone in your Wi-Fi. It worked from the simulator over the network address.

Small and large iPhones were checked as rendered pictures, because only the iPhone 17 Pro simulator may be used.

## 15 minutes with 5 people

People who have never seen Apogee, one at a time. Give them the phone with a fresh install. Say only: "Think out loud. I will not help." Do not explain anything.

| # | Say this | Watch for | Clear enough when |
|---|---|---|---|
| 1 | "Set it up and do the first thing it suggests." (5 min) | Where do they stop reading? Do they find Start? | 4 of 5 finish a task in 5 minutes |
| 2 | "You just remembered: call Sam on Friday at 3." (1 min) | Do they find +? Do they know where it went? | 5 of 5 save it, 4 of 5 can show it again |
| 3 | "Decide what matters today." (2 min) | Do they understand why only 3? | 4 of 5 in under 60 seconds |
| 4 | "You don't feel like doing this task. What now?" (2 min) | Just 5 minutes or I'm stuck? Or do they put the phone away? | 4 of 5 find one of them |
| 5 | "You want to build a habit." (2 min) | Do they look under the round icon? | 3 of 5 find Tools without help |

Then ask: **"How would you explain this app to a friend?"** (2 min). It is clear enough when 4 of 5 say something like "it shows me one thing to do and helps me start". If they talk about the space station or a to-do list with many features, it is not.

If task 1 or the last question fails, fix that before anything else. If only task 5 fails, the word "Tools" or the profile icon is the problem.
