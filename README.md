# <img src="fastlane/metadata/android/en-US/images/icon.png" width="48" align="absmiddle" /> Last Launcher

**The last launcher you'll ever need.**

A minimal, text-only Android launcher built for speed and zero distractions. No icons, no widgets, no clutter; Just your apps as plain text.

[![Donate](https://liberapay.com/assets/widgets/donate.svg)](https://liberapay.com/BW20)

![Feature graphic](fastlane/metadata/android/en-US/images/featureGraphic.png)

## Features

- **Fastest way to open apps** — swipe up, type a few letters, auto-launches on match
- **Keyboard-first** — keyboard opens automatically, search filters in real time
- **Zero distractions** — search-only mode hides everything until you type
- **Built-in task list** — swipe right for a simple task list with search and reorder
- **Pure black AMOLED** — true black in dark mode, easy on the eyes and battery
- **Retro theme** — optional CRT scanlines, glitch effects, monospace font, and neon glow
- **14 languages** — English, Dutch, German, French, Spanish, and more
- **Obsidian vault sync** — sync your task list to a local Obsidian vault (bidirectional, manual trigger)
- **Settings backup** — back up and restore pinned apps, tasks, and settings to your Obsidian vault

## Privacy

Last Launcher makes zero network calls. Everything stays on your device.

- No accounts, no analytics, no telemetry, no ads
- No internet permission required
- No Google Play Services required
- Works on privacy-focused ROMs (GrapheneOS, CalyxOS, LineageOS)

## Building from source

Requires [Nix](https://nixos.org/) with flakes enabled:

```sh
nix develop          # enter dev shell
flutter pub get      # fetch dependencies
flutter run          # run in debug mode
mask check           # format, analyze, and test
```

## Obsidian vault sync

Last Launcher can sync your task list to a local Obsidian vault using traditional file system paths. No network access is used — everything is local file I/O.

### Setup

1. Enable "Sync with Obsidian vault" in task settings
2. Grant "All files access" when prompted (opens Android Settings to toggle the permission)
3. Enter your vault folder path manually (e.g. `/storage/emulated/0/Documents/Obsidian/Test`) and tap Save
4. Use **Push to vault** / **Pull from vault** to sync your tasks

### Requirements

- Android 11+: the "All files access" permission (`MANAGE_EXTERNAL_STORAGE`) must be granted in Android Settings > Apps > Last Launcher > Permissions. On Android 10 and below this is not required.
- No file manager app is needed — the vault folder is entered as a plain text path.

### Backup / restore

You can also back up your entire launcher state (pinned apps, tasks, custom labels, hidden apps, and all settings) to `LastLauncher/backup.json` in your vault folder using the **Backup settings** / **Restore settings** buttons in task settings.


## Tech stack

- Flutter (Android only)
- SharedPreferences for persistence
- Platform channels for app listing and launch intents

## License

[EUPL 1.2](LICENSE), open source and copyleft.
