# Last Launcher

A minimal, text-only Android launcher built for speed and zero distractions. No icons, no widgets, no clutter — just your apps as plain text.

## Features

- **Fast app search** — swipe up, type a few letters, auto-launches on match
- **Keyboard-first** — keyboard opens automatically, search filters in real time
- **Text-only home screen** — pin your most-used apps, rename and reorder them
- **Built-in task list with sub-tasks** — swipe to manage tasks, indented sub-tasks, search, reorder, and link tasks to calendar events
- **AI assistant** — chat with NVIDIA Nemotron models with live SSE streaming, multi-conversation history (stored in your Obsidian vault), clickable links, hybrid web search + webpage reading (DuckDuckGo by default, or optional Tavily / Brave Search key), and tool calling to manage your tasks and calendar
- **Calendar (with Samsung / Android sync)** — monthly grid, event alerts/reminders, linked prep tasks, and two-way sync with Android's `CalendarContract` (Samsung Calendar, Google Calendar, etc.)
- **Pomodoro timer** — configurable lock-in & relax presets (`25/5`, `50/10`, `15/3`, or custom), persistent background countdown from the home bar or side panel, and native vibration + sound alerts
- **Pure black AMOLED** — true black in dark mode, plus customizable background color
- **Retro theme** — optional CRT scanlines, glitch effects, and monospace font
- **Obsidian vault sync** — sync your task list and AI conversations to a local Obsidian vault folder
- **Settings backup** — back up and restore pinned apps, tasks, custom labels, and settings

## AI Assistant & Web Search

1. Open **Settings → AI** and enter your NVIDIA NIM API key (`nvapi-...` from `build.nvidia.com/settings/api-keys`).
2. Pick your preferred Nemotron model (Bolt E4B, Lightning 30B, Super VL 120B, Ultra 550B, or Nano Omni 30B) and reasoning effort (for supported models).
3. *(Optional)* Add a **Tavily** (`tvly-...`) or **Brave Search** API key for web search — or leave it blank to use **DuckDuckGo** with zero configuration.
4. Assign **AI** to the left or right panel in **Settings → Home**.

## Calendar & Pomodoro

- Access **Calendar** and **Pomodoro** directly from the bottom-right tool bar on the home screen, or assign either as a left/right swipe panel in **Settings → Home**.
- Tap the sync icon in **Calendar** to grant calendar permissions and sync two-way with Samsung Calendar / Android's system calendar, including native alert reminders.

## Obsidian vault sync

Last Launcher can sync your task list (`LastLauncher/Tasks.md`) and AI conversations (`LastLauncher/AI Conversations.json`) to a local Obsidian vault folder.

### Setup

1. Enable "Sync with Obsidian vault" in task settings
2. Grant "All files access" when prompted (this opens Android Settings to toggle the permission)
3. Enter your vault folder path manually (e.g. `/storage/emulated/0/Documents/Obsidian/Test`) and tap Save
4. Use **Push to vault** / **Pull from vault** to sync your tasks

### Requirements

- Android 11+: the "All files access" permission must be granted in Android Settings
- No file manager app is needed — the vault folder is entered as a plain text path

### Backup / restore

Back up your entire launcher state (pinned apps, tasks, custom labels, hidden apps, and all settings) to `LastLauncher/backup.json` in your vault folder using the **Backup settings** / **Restore settings** buttons in task settings.

## Building from source

```sh
flutter pub get
flutter gen-l10n
flutter analyze
flutter build apk --release
```

## License

[EUPL 1.2](LICENSE), open source and copyleft.
