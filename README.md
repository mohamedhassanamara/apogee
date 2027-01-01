# Apogee

An app for iPhone and Android that organises a life: tasks, goals, habits, routines, sleep, focus, reading, sport, work and screen time, held together
by a calm space station that grows with what you finish.

**Mission Control** is the special part. The phone serves a full desktop workspace to any laptop on the same network. There is no cloud,
no account and no tracking. Everything stays on the phone.

**Learn** explains the station by flying it: 25 practices on the phone and 12 on the laptop use the real screens with sample data.

| | |
|---|---|
| ![Today](docs/screenshots/iphone-large-light/today.png) | ![Station](docs/screenshots/iphone-large-dark/station.png) |

![Week Planner](docs/screenshots/dashboard-1280-light/planner.png)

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
backup first (Me › Settings › Privacy and data › Save a full backup).

## Put it on an Android phone

Android 8 or newer. There is one version, and it matches Lite. You need the Android SDK (Android Studio installs it), no account.

1. Switch on USB debugging on the phone and connect it by cable.
2. Run it:
   ```bash
   flutter run --release --flavor Lite
   ```

For Google Play, make an upload key, describe it in `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`; the
file stays out of the repository) and run `flutter build appbundle --flavor Lite`. Without that file a release build is signed with the
debug key, which is fine for your own phone but not for the store.

Only on the iPhone: the import from Apple Health and closing apps. Android measures screen time itself once you allow *usage access* (an
app installed from a file may first need *Allow restricted settings* in its app info). The focus timer is a notification. The wake alarm needs the permissions *Notifications* and *Alarms & reminders*; Apogee asks for both when you switch it on.

## Permissions

Apogee asks only when you use the feature, and works without each of them.

| Permission | When | What it is for |
|---|---|---|
| Notifications | Welcome or Me › Notifications | Reminders, end of a focus session, wake-up below iOS 26 |
| Alarms (iOS 26) | When you switch on the wake-up alarm | Rings in Silent mode too |
| Local network | First start of Mission Control | Lets the laptop reach the phone |
| Health | Sleep or Sport | Reads sleep, workouts and steps. Writes nothing |
| Screen Time (Full) | Me › Screen time | Measuring and closing apps |
| Face ID | When you switch on the lock | Your passcode always works too |

## Open Mission Control

1. Put phone and laptop on the same Wi-Fi.
2. On the phone: Me › **Mission Control** › *Launch Mission Control*. The first time, allow *Local Network*.
3. Type the address from the phone into the laptop's browser, for example `http://192.168.1.23:8090`.
4. Both screens show six digits. If they match, tap *Trust this browser* or *Allow once* on the phone.
5. Keep Mission Control open on the phone. iOS stops the connection when Apogee goes to the background; the laptop then waits, keeps
   your task and plan edits, and sends them when the phone is back.
6. Only need the timer? On the Focus Wall click *Continue without phone*, then lock the phone. Focus sessions, breaks and the stopwatch
   run on the laptop alone. Launch Mission Control again later and the sessions arrive with their real times, on the right day.
   Until then keep the tab open and do not reload it, because the page itself comes from the phone. With another address in the
   meantime, use *Save as file* and then Data and browser › *Load unsent changes*.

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

`node tool/gen_website.mjs` brings drawings, colours and fonts over from the app, `node tool/check_website.mjs` checks the result.

| Read | For |
|---|---|
| [docs/SCREEN_TIME.md](docs/SCREEN_TIME.md) | Full and Lite, Apple's approval, what iOS allows |
| [docs/API.md](docs/API.md) | The API between phone and laptop |
| [docs/DECISIONS.md](docs/DECISIONS.md) | Why things are the way they are |
| [docs/WORDS.md](docs/WORDS.md) | One name per thing |
| [docs/screenshots](docs/screenshots) | App and dashboard in light and dark |
