# Mero Focus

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
  <img src="screenshots/timer.png" alt="Focus timer with the active task and countdown" width="30%">
  <img src="screenshots/tasks.png" alt="Daily planner with today's plan, fixed tasks and task list" width="30%">
  <img src="screenshots/reports.png" alt="Monthly report with focus time, goal line and daily chart" width="30%">
</p>

<p align="center">
  <img src="screenshots/reminders.png" alt="Reminders tab with smart reminder, suggestions and scheduled reminders" width="30%">
  <img src="screenshots/widgets.png" alt="Home-screen widgets: Today's tasks and Focus summary" width="30%">
  <img src="screenshots/overlay.png" alt="Floating timer chip over the home screen" width="30%">
</p>

<details>
<summary><strong>More screenshots: reports, sharing and the live notification</strong></summary>
<br>

<p align="center">
  <img src="screenshots/notification.png" alt="Running timer notification with progress ring, task, phase and actions" width="30%">
  <img src="screenshots/reports-overview.png" alt="Today's and weekly goals with focus totals" width="30%">
  <img src="screenshots/reports-analysis.png" alt="Time distribution by fixed task" width="30%">
</p>

<p align="center">
  <img src="screenshots/reports-peak-hours.png" alt="Peak hours grid by weekday and hour" width="30%">
  <img src="screenshots/reports-day-parts.png" alt="Your day, part by part" width="30%">
  <img src="screenshots/reports-streaks.png" alt="Streaks and goal calendar" width="30%">
</p>

<p align="center">
  <img src="screenshots/reports-insights.png" alt="Weekly insights and last week summary" width="30%">
  <img src="screenshots/reports-achievements.png" alt="Focus-hour tier, medals and achievements" width="30%">
  <img src="screenshots/reports-day.png" alt="Single day breakdown with sessions" width="30%">
</p>

<p align="center">
  <img src="screenshots/reports-preview.png" alt="Shareable story image preview" width="31%">
  <img src="screenshots/reports-share.png" alt="Share and export options: text, story image, file and hide task names" width="31%">
</p>

</details>

---

## 🚀 Features

### ⏱️ A timer that stays out of your way
- Configurable work, short-break and long-break sessions, plus how often a long break appears.
- Two timer styles — a minimal rounded **arc** and a bold **flip-digit bar** — with a distraction-free fullscreen mode.
- Pick a task (and a subtask) before you start, so every session is attributed to real work.
- Auto-advance between focus and breaks, pause/resume, skip, reset and end.
- Optionally **keep the timer running in the background** with a live notification, a floating overlay over other apps, and a battery-optimization exemption; the first session asks once whether to enable the floating timer.
- The running-timer notification is built to be read at a glance: the remaining time sits inside a progress ring, beside the task name, phase and round, with the finish time and Pause/End buttons underneath (pause is hidden while strict mode forbids it).
- Leaving the app is deliberate: with a session live the exit dialog offers to keep it running, and the floating chip stays visible however you leave — back, home or recents — so the countdown is never silently killed. The chip shows the phase, task, time and a progress bar; tap it to return to Mero Focus, or tap × to hide it until you come back. Only one notification is shown.

### 🗓️ A planner built around real focus days
- **Today / Tomorrow / This week** scopes with a day overview of completed vs. remaining work.
- Tasks with priorities, due dates, estimated pomodoros and subtasks.
- **Fixed tasks** (subjects) for the things you work on all year, with their own labels and colors.
- Goals and exam countdowns that translate a target date into a per-day plan.
- Completed-task history and quick restart of finished work.

### 🧩 Home-screen widgets
- **Today's tasks** — unfinished tasks due today with their pomodoro dots; tick a task to finish it, tap play to start focusing on it, or tap **+** to add a task.
- **Focus summary** — today's focus time, current streak and goal days in one row.
- Both tiles redraw when tasks, sessions, preferences or the app language change, and keep the selected language and RTL layout.

### 📊 Analytics worth paying for — except they're free
Most competitors lock real analysis behind a subscription. Here it is part of the app.

- **Overview** — focus time, sessions, streaks, daily-goal progress and a contribution-style activity calendar.
- **Activity** — daily and weekly goals, weekly reviews, goal calendar and a year heatmap.
- **Analysis** — peak hours, time-of-day distribution, weekday trends, custom ranges and smart highlights ("your best hours", "you focus 23% longer in the morning").
- **Achievements** — focus score, medals, hour tiers, streak tracks, session history and a full **Year Review**.
- Compare any period with the previous one, drill into any day, and filter by focus/break/unfinished sessions.

### 📤 Share your progress
- One-tap **text summary** for chats.
- Share-ready **story (9:16) and post (4:5) images** with your top tasks and stats, plus a **Hide task names** switch for privacy.
- **CSV** export for spreadsheets.

### 🔔 Reminders
- One-off, daily or weekday reminders, optionally linked to a fixed task, with suggested focus sessions.
- Four smart reminders, enabled by default and individually switchable with their own time: keep your streak, finish today's focus goal, clear tasks due today, and catch a study-goal deadline that is close.
- Repeating alarms are handed to Android itself, so they survive reboots, app updates and long stretches without opening the app; exact alarms fire to the minute when the system permission is granted.
- A "Start now" action on reminder notifications that opens the app straight into a focus session (for the linked task, or a general one), and a "Remind me in 10 minutes" action; reminders live in their own tab in the bottom bar.
- Optional weekly report notification.
- A separate timer-end chime. The ambient soundscape is paused for now; its code and loops stay in the repo.

### 💾 Backup & restore — your data, your folder
- Pick any folder through Android's Storage Access Framework; Mero Focus keeps the permission and writes gzipped JSON snapshots there, on-device.
- Automatic backups run after data changes and keep the latest three, alongside manual backups you trigger from Settings and safety copies taken before every restore.
- Files are named `mero_focus_<manual|automatic|safety>_<UTC timestamp>.json.gz`, so they can be copied to a drive, kept in the cloud or carried to a new phone by hand.
- Restoring starts with a preview of the chosen file — date, kind, app version, sessions, tasks, subjects, habits, reminders and goals — then replaces the database and preferences together and reloads reminders and widgets.
- Restore always works from a file you pick, so it also covers an uninstall or a new device, with or without a backup folder configured.
- No account, no cloud and no network: the backup belongs entirely to the folder you choose.

### 🎨 A calm, consistent identity
- One deliberate look: dark, low-glare paper surfaces over a generated collage backdrop, with torn-paper progress marks and flat, zero-elevation cards.
- A **single fixed salmon accent** — no colour picker — so the timer, planner and reports all read as the same app.
- IBM Plex Sans + IBM Plex Sans Arabic typography, with a tightened, modern type scale.
- Full **Arabic and English** localization, including RTL layout, switchable from Settings.
- Settings also holds language, backup & restore, background-permission controls and an About page with contact and legal links.

---

## 🏗️ Technical Architecture

The project is deliberately structured to stay maintainable as features grow.

### Clean Architecture, feature-first

```
lib/
├── app/                   # app-level actions that stitch features together
├── core/                  # theme, routing, DI, database, backup, platform, widgets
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
    ├── settings/          # language, background and app actions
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
| **Backup** | Gzipped JSON snapshots via Android's Storage Access Framework | A user-owned offline copy with no account or cloud dependency |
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
- The publishable Android flavor is named **`prod`**, because AGP forbids a product flavor named `release`; its application id is still `com.sleman.mero_focus`.

These constraints will be revisited once the SDK moves to Dart 3.12+.

### Vendored plugins

`flutter_overlay_window` and `flutter_foreground_task` are vendored under
`third_party/` so the app can own two pieces of native behaviour the published
APIs do not expose: the floating timer no longer posts its own (second)
notification, tapping it opens the app, and the single running-timer
notification is drawn with the app's own dark card layout — a progress ring
around the remaining time, task and phase/round text, finish time and
in-layout actions. Only those patches differ from upstream — see
[`third_party/README.md`](third_party/README.md) for the exact files and how
to re-apply them when updating.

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

---

## 🗺️ Roadmap

- **Capture → Review**: quick capture of notes/questions and spaced-repetition review (screens are scaffolded).
- **App locking**: block distracting apps during a focus session.
- **Optional cloud sync and Google sign-in** on top of the local backup/restore that already ships.
- **Leaderboards**: daily, weekly and monthly boards — optional, with no account required to use the app and no task names shown on a leaderboard.

---

## 🤝 Contributing

Contributions, issues and feature requests are welcome. Open an issue first for larger changes, keep commits focused, and make sure `flutter analyze` and `flutter test` are clean.

## 📄 License

Mero Focus is released under the [MIT License](LICENSE).

## 👨‍💻 Developer

- **Sleman Dayoub**
- [LinkedIn](https://www.linkedin.com/in/sleman-dayoub-6b95a6284/)

⭐ If you find the project useful or interesting, a star goes a long way.
