# Last Launcher

A minimal, text-only Android launcher built for speed and zero distractions. No icons, no widgets, no clutter — just your apps as plain text.

## Features

- **Fast app search** — swipe up, type a few letters, auto-launches on match
- **Keyboard-first** — keyboard opens automatically, search filters in real time
- **Text-only home screen** — pin your most-used apps, rename and reorder them
- **Built-in task list** — swipe right for a simple task list with search and reorder
- **Pure black AMOLED** — true black in dark mode
- **Retro theme** — optional CRT scanlines, glitch effects, and monospace font
- **Obsidian vault sync** — sync your task list to a local Obsidian vault folder
- **Settings backup** — back up and restore pinned apps, tasks, and settings

## Obsidian vault sync

Last Launcher can sync your task list to a local Obsidian vault folder. Everything stays on your device — no network access is used.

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

Requires [Nix](https://nixos.org/) with flakes enabled:

```sh
nix develop          # enter dev shell
flutter pub get      # fetch dependencies
flutter run          # run in debug mode
mask check           # format, analyze, and test
```

## License

[EUPL 1.2](LICENSE), open source and copyleft.
