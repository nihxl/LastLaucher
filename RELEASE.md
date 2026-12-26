# Last Launcher

A minimal, text-only Android launcher focused on speed and simplicity.

## Features

- **Instant app search** — swipe up, type a few letters, auto-launches on match
- **Text-only home screen** — pin, rename, and reorder your most-used apps
- **Integrated task list with sub-tasks** — swipe right for a task list with indented sub-tasks, search, reorder, and event-linked prep tasks
- **AI assistant** — NVIDIA Nemotron chat with live SSE streaming, multi-conversation history in Obsidian vault, Markdown & code block rendering, clickable links, selectable/copyable text, retry & stop controls, hybrid web search + webpage reading, and tool calling for tasks, calendar, and your Obsidian vault
- **Calendar (with Samsung / Android sync)** — monthly grid, event alert reminders, linked prep tasks, and two-way sync via Android `CalendarContract`
- **Pomodoro timer** — lock-in & relax presets (`25/5`, `50/10`, `15/3`, or custom), background timer from the home bar or side panel, native vibration, and customizable alert sound picker
- **Three themes** — System, Light, Dark (pure black AMOLED), and Extra (CRT scanlines and glitch text)
- **Obsidian vault sync** — sync tasks and AI conversations, plus AI browsing/reading/writing of vault folders and notes

## Download

Download the release APK:

**Last Launcher v1.4.0** — [app-release.apk](build/app/outputs/flutter-apk/app-release.apk) (25.5 MB)

Install the APK on your Android device, then grant "All files access" in Android Settings if you plan to use Obsidian vault sync (and Calendar permission if you want Samsung / system calendar sync).

### What's New in v1.4.0

- **Fixed release networking:** added missing `INTERNET` permission in `AndroidManifest.xml` so AI chat and web search work in release builds.
- **AI Markdown & code blocks:** renders `#` / `##` / `###` headings, `**bold**`, `*italic*`, `` `inline code` ``, and bordered horizontally scrollable fenced code blocks (cleanly displaying LaTeX equations and multi-line snippets).
- **AI Retry & Stop controls:** added a **Stop** button (swaps with Send while generating), **Retry** on error banners, and a **Retry** icon on the last assistant message.
- **AI text selection & copying:** wrapped chat messages in `SelectionArea` for partial snippet selection, plus a one-tap copy icon and long-press copy.
- **Aligned AI input bar:** centered the chat textbox and send/stop button.
- **Two-way calendar sync improvements:** prefers visible, synced, primary writable calendars (Samsung/Google) for `Last Launcher → Samsung Calendar` inserts and filters `Instances` to visible calendars.
- **Obsidian vault tools for AI:** added `list_vault_files` (with folder/subfolder support and hidden-folder skipping), `read_vault_file`, and `write_vault_file`.
- **Customizable Pomodoro alert sound:** added Android system ringtone/alarm/notification picker (plus Silent) in the Pomodoro header.
- **CRT scanline visibility:** improved scanline contrast and brightness awareness in the **Extra** theme.

### Building from source

```sh
flutter pub get
flutter gen-l10n
flutter analyze
flutter build apk --release
```

The release APK will be at `build/app/outputs/flutter-apk/app-release.apk`.
