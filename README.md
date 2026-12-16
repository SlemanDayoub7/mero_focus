# Mero Focus

<img width="1600" height="400" alt="Mero Focus cover" src="screenshots/cover.jpg" />

**Your calm, offline-first focus companion — a Pomodoro timer, a daily planner, and beautiful analytics that are 100% free.**

A showcase of production-grade Flutter development: Clean Architecture, Drift persistence, Riverpod state, full Arabic/English RTL support, and deep native Android integration (foreground service, floating overlay, notifications, home widgets).

<p>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.41-02569B?style=for-the-badge&logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.11-0175C2?style=for-the-badge&logo=dart&logoColor=white">
  <img alt="Android" src="https://img.shields.io/badge/Android-8.0%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white">
  <img alt="Offline first" src="https://img.shields.io/badge/Offline-100%25-2ea44f?style=for-the-badge">
</p>

## 📸 App Preview

<p align="center">
  <img src="screenshots/1.jpg" alt="Focus timer" width="30%">
  <img src="screenshots/2.jpg" alt="Planner" width="30%">
  <img src="screenshots/3.jpg" alt="Reports overview" width="30%">
</p>

<p align="center">
  <img src="screenshots/4.jpg" alt="Reports analysis" width="30%">
  <img src="screenshots/5.jpg" alt="Achievements" width="30%">
  <img src="screenshots/6.jpg" alt="Settings" width="30%">
</p>

---

## 🚀 Features

### ⏱️ A timer that stays out of your way
- Configurable work, short-break and long-break sessions, plus how often a long break appears.
- Two timer styles — a minimal rounded **arc** and a bold **flip-digit bar** — with a distraction-free fullscreen mode.
- Pick a task (and a subtask) before you start, so every session is attributed to real work.
- Auto-advance between focus and breaks, pause/resume, skip, reset and end.
- Optionally **keep the timer running in the background** with a live notification, a floating overlay over other apps, and a battery-optimization exemption.
- The notification is designed to be read at a glance — the remaining time sits in a salmon pill, with the phase and round on one line and the finish time on the next, plus pause/resume and end actions (pause is hidden while strict mode forbids it).
- Leaving the app is deliberate: with a session live the exit dialog offers to keep it running, and the floating timer appears however you leave — back, home or recents — so the countdown is never silently killed. Tap the chip to come straight back; close it to keep it out of the way until next time. Only one notification is shown.

### 🗓️ A planner built around real focus days
- **Today / Tomorrow / This week** scopes with a day overview of completed vs. remaining work.
- Tasks with priorities, due dates, estimated pomodoros and subtasks.
- **Fixed tasks** (subjects) for the things you work on all year, with their own labels and colors.
- Goals and exam countdowns that translate a target date into a per-day plan.
- Completed-task history and quick restart of finished work.

### 📊 Analytics worth paying for — except they're free
Most competitors lock real analysis behind a subscription. Here it is part of the app.

- **Overview** — focus time, sessions, streaks, daily-goal progress and a contribution-style activity calendar.
- **Activity** — daily and weekly goals, weekly reviews, goal calendar and a year heatmap.
- **Analysis** — peak hours, time-of-day distribution, weekday trends, custom ranges and smart highlights ("your best hours", "you focus 23% longer in the morning").
- **Achievements** — focus score, medals, hour tiers, streak tracks, session history and a full **Year Review**.
- Compare any period with the previous one, drill into any day, and filter by focus/break/unfinished sessions.

### 📤 Share your progress
- One-tap **text summary** for chats.
- Share-ready **story / post images** with your top tasks and stats.
- **CSV** export for spreadsheets.

### 🔔 Reminders & ambience
- One-off, daily or weekday reminders, optionally linked to a task, with smart morning/evening suggestions.
- Repeating alarms are handed to Android itself, so they survive reboots, app updates and long stretches without opening the app; exact alarms fire to the minute when the system permission is granted.
- A "start now" button on every reminder notification that jumps straight into a focus session, and a "remind me in 10 minutes" action; reminders live in their own tab in the bottom bar, and a test notification button checks the channel.
- Optional weekly report notification.
- Ambient soundscape while you focus: white, brown and pink noise, rain, forest, sea, café and birds.
- A separate timer-end chime.

### 🎨 A calm, consistent identity
- One deliberate look: dark, low-glare paper surfaces over a generated collage backdrop, with torn-paper progress marks and no drop shadows.
- A **single fixed salmon accent** — no colour picker — so the timer, planner and reports all read as the same app.
- IBM Plex Sans + IBM Plex Sans Arabic typography, with a tightened, modern type scale.
- Full **Arabic and English** localization, including RTL layout, switchable from Settings.

---

## 🏗️ Technical Architecture

The project is deliberately structured to stay maintainable as features grow.

### Clean Architecture, feature-first

```
lib/
├── app/                   # app-level actions that stitch features together
├── core/                  # theme, routing, DI, database, platform, widgets
├── l10n/                  # generated ARB localizations
└── features/
    ├── focus/             # shared focus core: sessions, analytics, tasks
    │   ├── domain/        # entities, repositories, pure-Dart analytics
    │   ├── data/          # Drift repositories, session store
    │   └── presentation/  # providers, actions and shared widgets
    ├── timer/             # Pomodoro screen, engine and styles
    ├── planner/           # tasks, subjects, reminders
    ├── reports/           # insights, calendars, sharing
    ├── home/              # tab shell and the deliberate exit flow
    ├── background_overlay/# foreground service + floating timer
    ├── integrations/      # home widget bridge and system surfaces
    ├── settings/          # sound, language and app actions
    ├── capture/           # quick capture (in progress)
    └── review/            # spaced review (in progress)
```

Features that own state are split into `domain/` (pure Dart: no Flutter, Drift or
data/presentation imports), `data/` (implements the domain ports) and
`presentation/` (providers, pages, widgets); `home` and `settings` are
presentation-only, and `integrations` hosts the home-widget bridge. `timer`,
`planner` and `reports` depend only on the shared `focus` core, `settings`
also reads `background_overlay` for the permission controls, `home` composes
their pages and `background_overlay` may reach `timer` for the live session.

The dependency graph is enforced by
[`test/architecture/feature_boundaries_test.dart`](test/architecture/feature_boundaries_test.dart),
which also keeps `core` free of feature imports (the router is the single
composition root) and vendor and generated code untouched.

### Key decisions

| Area | Choice | Why |
| --- | --- | --- |
| **State** | `flutter_riverpod` 3 with hand-written providers | Testable DI and easy overrides without codegen constraints |
| **Persistence** | Drift 2.34 on SQLite | Typed queries, migrations and reactive streams |
| **Local settings** | `shared_preferences` | Small, fast key-value state; Hive only inside the capture/review scaffolds |
| **Navigation** | Small explicit router on Navigator 1.0 | No route strings scattered through widgets |
| **Localization** | Flutter `gen-l10n` + ARB files | Type-safe strings and first-class RTL |
| **Theme** | Token-based paper palette, spacing and type scale | One source of truth; the app ships a single dark identity |
| **Native** | `flutter_foreground_task`, `flutter_overlay_window`, `flutter_local_notifications`, `home_widget` | Real background timers, not fake ones |

### Implementation notes (SDK-forced)

The project targets Flutter 3.41 / Dart 3.11, whose SDK pins `meta 1.17.0` and narrows the analyzer range:

- Riverpod providers are written manually instead of using `riverpod_generator`; the architecture is unchanged.
- `riverpod_lint` / `custom_lint` are not installed because they require a newer analyzer.
- `build_runner`, `drift` and `drift_dev` are pinned to compatible versions.
- `permission_handler` stays on 12.0.3 (the AGP-8 compatible line).
- The publishable Android flavor is named **`prod`**, because AGP forbids a product flavor named `release`; its application id is still `com.sleman.miro_focus`.

These constraints will be revisited once the SDK moves to Dart 3.12+.

### Vendored plugins

`flutter_overlay_window` and `flutter_foreground_task` are vendored under
`third_party/` so the app can own two pieces of native behaviour the published
APIs do not expose: the floating timer no longer posts its own (second)
notification, tapping it opens the app, and the single running-timer
notification is drawn with the app's own paper-chip layout. Only those patches
differ from upstream — see [`third_party/README.md`](third_party/README.md) for
the exact files and how to re-apply them when updating.

---

## 🔧 Installation & Setup

### Prerequisites
- Flutter 3.41.x (Dart 3.11)
- Android SDK + a device or emulator (minSdk 26)
- Android Studio / VS Code

### Clone and run

```bash
git clone https://github.com/SlemanDayoub7/mero_focus.git
cd mero_focus
```

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run
```

`flutter run` uses the dev environment by default. To use the flavored entry points:

```bash
flutter run --flavor dev -t lib/main_dev.dart
```

### Release build

#### 1. Version

`pubspec.yaml` holds `version: 1.0.0+1` (`versionName+versionCode`). Increase the build number (`+N`) for every store upload — Play rejects a repeated `versionCode`.

#### 2. Signing (already set up, one-time)

The upload key is deliberately outside git:

- `android/upload-keystore.jks` — the private key (PKCS12, alias `upload`, valid until 2054).
- `android/key.properties` — store/key passwords and alias; already ignored by git.

**Back both files up now.** Losing the upload key means requesting a key reset from Play before shipping the next update. `android/app/build.gradle.kts` reads them automatically; it only falls back to the debug key when `key.properties` is missing (so `flutter run --release` keeps working).

#### 3. Build the artifacts

Play Store (recommended — Play splits per ABI and density automatically):

```bash
flutter build appbundle --release --flavor prod -t lib/main_release.dart
```

→ `build/app/outputs/bundle/prodRelease/app-prod-release.aab`

Split per ABI, for direct install/distribution:

```bash
flutter build apk --release --split-per-abi --flavor prod -t lib/main_release.dart
```

→ `build/app/outputs/flutter-apk/`

| File | Device |
| --- | --- |
| `app-arm64-v8a-prod-release.apk` | Almost every phone from ~2016 on (share this one) |
| `app-armeabi-v7a-prod-release.apk` | Older 32-bit phones only |
| `app-x86_64-prod-release.apk` | Emulators / Chromebooks |

Each APK contains a single ABI, so it is much smaller than a universal build. Android gives each split its own `versionCode` (base `+1000` for armeabi-v7a, `+2000` for arm64-v8a, `+4000` for x86_64) so devices never consider an ABI downgrade, so `1.0.0+1` ships as `1001` / `2001` / `4001`. Split APKs are for direct distribution; upload the AAB to Play instead, where the version code stays the plain `+1`. The prod build uses `com.sleman.miro_focus` while the dev build is `com.sleman.miro_focus.dev`, so both can sit on the same phone. Installing an update signed with a different key (for example an older debug-signed release) requires uninstalling that copy first.

To deobfuscate crash reports later, add `--obfuscate --split-debug-info=build/symbols` and archive the generated `build/symbols` folder **outside** the repo.

#### 4. Play Console checklist

- Create the app with package id `com.sleman.miro_focus` (cannot be changed later).
- Play App Signing is mandatory for new apps; the `.jks` above is the *upload* key.
- Store listing: 512×512 icon, 1024×500 feature graphic, at least 2 phone screenshots, short/full description (Arabic + English).
- Privacy policy URL and the Data safety form. The app stores everything on-device, so declare "no data collected".
- Content rating questionnaire, target audience, ads declaration (no ads).
- Sensitive permissions to justify in App content → Permissions:
  - `SYSTEM_ALERT_WINDOW` — the floating focus timer.
  - `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` — keeps focus/reminder timers alive (restricted; explain the core flow).
  - `FOREGROUND_SERVICE_SPECIAL_USE` — subtypes `focus_timer_continuity` and `floating_focus_timer`.
  - `SCHEDULE_EXACT_ALARM` — focus reminders must fire to the minute.
- Run `flutter analyze` and `flutter test` on the release commit, then upload the AAB to the internal testing track first.


### Checks

```bash
flutter analyze
flutter test
```

`flutter test` runs the unit and widget suites, including
[`test/architecture/feature_boundaries_test.dart`](test/architecture/feature_boundaries_test.dart),
which fails the build if a feature starts importing across the boundaries above.
The golden previews under `test/preview/` are review artefacts: they are
rendered on demand with
`flutter test test/preview/paper_preview_golden.dart --update-goldens` and are
deliberately excluded from the normal suite.

CI runs `flutter pub get`, `flutter gen-l10n`, `flutter analyze` and
`flutter test` on every push and pull request to `main`.

---

## 🗺️ Roadmap

- **Capture → Review**: quick capture of notes/questions and spaced-repetition review (screens are scaffolded).
- **App locking**: block distracting apps during a focus session.
- **Local backup/restore** and, later, optional cloud sync.
- **Gamified modes**: evolving characters and long-term progression.

---

## 🤝 Contributing

Contributions, issues and feature requests are welcome. Open an issue first for larger changes, keep commits focused, and make sure `flutter analyze` and `flutter test` are clean.

## 👨‍💻 Developer

- **Sleman Dayoub**
- [LinkedIn](https://www.linkedin.com/in/sleman-dayoub-6b95a6284/)

⭐ If you find the project useful or interesting, a star goes a long way.
