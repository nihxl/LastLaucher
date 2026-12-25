# Last Launcher

A minimal, text-only Android launcher focused on speed and simplicity.

## Features

- **Instant app search** — swipe up, type a few letters, auto-launches on match
- **Text-only home screen** — pin, rename, and reorder your most-used apps
- **Integrated task list with sub-tasks** — swipe right for a task list with indented sub-tasks, search, reorder, and event-linked prep tasks
- **AI assistant** — NVIDIA Nemotron chat with live SSE streaming, multi-conversation history in Obsidian vault, clickable links, hybrid web search + webpage reading (DuckDuckGo, Tavily, or Brave), and tool calling for tasks & calendar
- **Calendar (with Samsung / Android sync)** — monthly grid, event alert reminders, linked prep tasks, and two-way sync via Android `CalendarContract`
- **Pomodoro timer** — lock-in & relax presets (`25/5`, `50/10`, `15/3`, or custom), background timer from the home bar or side panel, and native vibration + sound alerts
- **Three themes** — System, Light, Dark (pure black AMOLED), and Extra (CRT scanlines and glitch text)
- **Obsidian vault sync** — sync tasks and AI conversations to a local Obsidian vault folder

## Obsidian vault sync

Enable "Sync with Obsidian vault" in task settings, grant "All files access" in Android Settings, enter your vault folder path, then use **Push to vault** / **Pull from vault** to sync your tasks.

## Download

Download the release APK:

**Last Launcher v1.3.0** — [app-release.apk](build/app/outputs/flutter-apk/app-release.apk) (25.3 MB)

Install the APK on your Android device, then grant "All files access" in Android Settings if you plan to use Obsidian vault sync (and Calendar permission if you want Samsung / system calendar sync).

### Building from source

```sh
flutter pub get
flutter gen-l10n
flutter analyze
flutter build apk --release
```

The release APK will be at `build/app/outputs/flutter-apk/app-release.apk`.
