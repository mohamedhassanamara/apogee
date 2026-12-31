# Apogee

An iPhone app that helps you get the important things done, in four small steps: **Capture** what is on your mind, **Choose** up to three
things for today, **Do** one at a time, **Close** the day. Once a week, a short **Reset**.

Habits, routines, sleep, social media limits, reading, sport and work tracking are tools: off until you want one. A small space station
grows with what you finish.

**Mission Control** is the special part. The iPhone serves a full desktop workspace to any laptop on the same network. There is no cloud,
no account and no tracking. Everything stays on the phone.

| | |
|---|---|
| ![Today](docs/clarity/after/phone/large-light/today.webp) | ![Choose your 3](docs/clarity/after/phone/large-dark/choose.webp) |

![Plan on the laptop](docs/clarity/after/laptop/1280-light/plan.webp)

## What you need

- A Mac with Xcode 26 or newer, CocoaPods and Flutter 3.50.2 or newer
- An iPhone with iOS 17 or newer (real alarms need iOS 26)
- An Apple account. Which kind depends on the version:

| Version | What is different | Account |
|---|---|---|
| **Lite** (default) | Screen time is typed in by hand, nothing is blocked | A free Apple account should do. A free build stops opening after 7 days and is then installed again; your data stays |
| **Full** | iOS measures screen time and closes the apps you choose | Paid Apple Developer membership |

Start with Lite.

## Put it on your iPhone

1. **Get the packages.**
   ```bash
   flutter pub get
   ```
2. **Choose your own identifier.** Open `ios/Flutter/Identity.xcconfig` and change the first value to something only you use, for example
   `com.yourname.apogee`. The app, its extensions and the shared App Group all follow from this line.
3. **Prepare the phone.** Connect it by cable, tap *Trust*, then switch on Settings › Privacy & Security › Developer Mode. The phone restarts.
4. **Sign.** Open the workspace:
   ```bash
   open ios/Runner.xcworkspace
   ```
   Add your account in Xcode › Settings › Accounts. Click the blue *Runner* project, open *Signing & Capabilities* and choose your team:
   - Lite: for the targets `Runner` and `ApogeeWidgets`
   - Full: also for `ScreenMonitor`, `ShieldLook`, `ShieldButtons` and `ScreenReport`
5. **Run it.** Use release, because a debug build only opens while the Mac is attached.
   ```bash
   flutter run --release --flavor Lite
   ```
   For the Full version:
   ```bash
   flutter run --release --flavor Full
   ```
6. **Trust yourself, once.** If iOS says *Untrusted Developer*, open Settings › General › VPN & Device Management and trust your account.

If Xcode says the identifier is not available, choose another one in step 2. Changing it later makes a new app with empty data, so export a
backup first (Profile › Your data › Save a full backup).

## Permissions

Apogee asks only when you use the feature, and works without each of them.

| Permission | When | What it is for |
|---|---|---|
| Notifications | First plan or Profile › Reminders | Reminders, end of a session, wake-up below iOS 26 |
| Alarms (iOS 26) | When you switch on the wake-up alarm | Rings in Silent mode too |
| Local network | First start of Mission Control | Lets the laptop reach the phone |
| Health | Sleep or Sport | Reads sleep, workouts and steps. Writes nothing |
| Screen Time (Full) | Profile › Social media limits | Measuring and closing apps |
| Face ID | When you switch on the lock | Your passcode always works too |

## Open Mission Control

1. Put phone and laptop on the same Wi-Fi.
2. On the phone: Profile › **Use Apogee on your laptop** › *Turn on Mission Control*. The first time, allow *Local Network*.
3. Type the address from the phone into the laptop's browser, for example `http://192.168.1.23:8090`.
4. Both screens show six digits. If they match, tap *Trust this browser* or *Allow once* on the phone.
5. Keep Mission Control open on the phone. iOS stops the connection when Apogee goes to the background; the laptop then waits, keeps
   your task and plan edits, and sends them when the phone is back.
6. Only need the timer? Under Tools › Session click *Continue without phone*, then lock the phone. Sessions, breaks and the stopwatch
   run on the laptop alone. Turn Mission Control on again later and the sessions arrive with their real times, on the right day.
   Until then keep the tab open and do not reload it, because the page itself comes from the phone. With another address in the
   meantime, use *Save as file* and then Tools › Backup and files › *Load unsent changes*.

**It does not connect?**
- Check Settings › Privacy & Security › Local Network › Apogee.
- Guest, hotel and office networks often keep devices apart. Use the iPhone's Personal Hotspot and connect the laptop to it.
- Switch off a VPN on either device.

The connection is plain HTTP and **not encrypted**. Use it on networks you trust.

## Develop

```bash
tool/check.sh
```

checks format, analysis, all Dart tests, texts and the dashboard. To work on the dashboard without a phone, start the same server on the Mac with
demo data:

```bash
dart run tool/dev_server.dart --demo
```

Browser tests run against that server:

```bash
cd web_dashboard && npm install && npx playwright install chromium && npx playwright test
```

After changing the dashboard, `tool/build_dashboard.sh` puts the finished files into the app.

## Website

`website/` is the landing page: plain HTML, CSS and JavaScript, no build step, no third-party requests. Look at it locally with:

```bash
python3 -m http.server 8080 -d website
```

It is published by `.github/workflows/website.yml` on every push to `main` that changes `website/`. Once, before the first run, open the
repository on GitHub and choose Settings › Pages › Source › **GitHub Actions**. A private repository needs a paid GitHub plan for Pages.

`node tool/gen_website.mjs` brings drawings, colours and fonts over from the app (its first lines say how to renew the pictures too),
`node tool/gen_og.mjs` renews the picture for link previews, `node tool/check_website.mjs` checks the result.

| Read | For |
|---|---|
| [docs/SCREEN_TIME.md](docs/SCREEN_TIME.md) | Full and Lite, Apple's approval, what iOS allows |
| [docs/API.md](docs/API.md) | The API between phone and laptop |
| [docs/DECISIONS.md](docs/DECISIONS.md) | Why things are the way they are |
| [docs/clarity](docs/clarity) | The redesign: method, words, decisions, pictures before and after |
| [docs/screenshots](docs/screenshots) | The app before the redesign |
