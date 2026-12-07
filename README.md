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

### 🗓️ A planner built around real study days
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
- Designed one-page **PDF** report via the system share sheet.

### 🔔 Reminders & ambience
- One-off or daily reminders, optionally linked to a task, with smart morning/evening suggestions.
- Optional weekly report notification.
- Ambient soundscape while you focus: white, brown and pink noise, rain, forest, sea, café and birds.
- A separate timer-end chime.

### 🎨 Make it yours
- Light, dark or system theme with layered, low-glare surfaces.
- **16 hand-picked accent colors** applied consistently across the whole app.
- IBM Plex Sans + IBM Plex Sans Arabic typography, with a tightened, modern type scale.
- Full **Arabic and English** localization, including RTL layout.
- A study companion: an animated Rive character (currently a placeholder rig) that reacts to the timer and speaks short coaching lines.

---

## 🏗️ Technical Architecture

The project is deliberately structured to stay maintainable as features grow.

### Clean Architecture, feature-first

```
lib/
├── core/                  # theme, routing, DI, database, widgets, l10n
└── features/
    ├── pomodoro/          # timer, planner, reports
    │   ├── domain/        # entities, repositories, use cases, stats
    │   ├── data/          # Drift repositories, services
    │   └── presentation/  # pages, widgets, controllers
    ├── background_overlay/# foreground service + floating timer
    ├── characters/        # Rive companion + speech
    ├── capture/           # quick capture (in progress)
    ├── review/            # spaced review (in progress)
    └── settings/
```

Domain code has no Flutter or database imports. Data implements domain ports. Presentation talks to providers, never to Drift directly.

### Key decisions

| Area | Choice | Why |
| --- | --- | --- |
| **State** | `flutter_riverpod` 3 with hand-written providers | Testable DI and easy overrides without codegen constraints |
| **Persistence** | Drift 2.34 on SQLite | Typed queries, migrations and reactive streams |
| **Local settings** | `shared_preferences` + Hive (legacy) | Small, fast key-value state |
| **Navigation** | Small explicit router on Navigator 1.0 | No route strings scattered through widgets |
| **Localization** | Flutter `gen-l10n` + ARB files | Type-safe strings and first-class RTL |
| **Theme** | Token-based palette, spacing and type scale | One source of truth for both themes |
| **Native** | `flutter_foreground_task`, `flutter_overlay_window`, `flutter_local_notifications`, `home_widget` | Real background timers, not fake ones |

### Implementation notes (SDK-forced)

The project targets Flutter 3.41 / Dart 3.11, whose SDK pins `meta 1.17.0` and narrows the analyzer range:

- Riverpod providers are written manually instead of using `riverpod_generator`; the architecture is unchanged.
- `riverpod_lint` / `custom_lint` are not installed because they require a newer analyzer.
- `build_runner`, `drift` and `drift_dev` are pinned to compatible versions.
- `permission_handler` stays on 12.0.3 (the AGP-8 compatible line).
- The publishable Android flavor is named **`prod`**, because AGP forbids a product flavor named `release`; its application id is still `com.sleman.miro_focus`.

These constraints will be revisited once the SDK moves to Dart 3.12+.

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

### Build a release APK

```bash
flutter build apk --release --flavor prod -t lib/main_release.dart
```

> The release build currently signs with the debug key (see `android/app/build.gradle.kts`). Add a real signing config before publishing.

### Checks

```bash
flutter analyze
```

CI runs `flutter pub get`, `flutter gen-l10n` and `flutter analyze` on every push and pull request to `main`.

---

## 🗺️ Roadmap

- **Capture → Review**: quick capture of notes/questions and spaced-repetition review (screens are scaffolded).
- **Study companion**: replace the placeholder Rive rig with full character animation and richer voice coaching.
- **App locking**: block distracting apps during a focus session.
- **Local backup/restore** and, later, optional cloud sync.
- **Gamified modes**: evolving characters and long-term progression.

---

## 🤝 Contributing

Contributions, issues and feature requests are welcome. Open an issue first for larger changes, keep commits focused, and make sure `flutter analyze` is clean.

## 👨‍💻 Developer

- **Sleman Dayoub**
- [LinkedIn](https://www.linkedin.com/in/sleman-dayoub-6b95a6284/)

⭐ If you find the project useful or interesting, a star goes a long way.
