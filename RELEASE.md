# Last Launcher

A minimal, text-only Android launcher focused on speed and simplicity.

## Features

- **Instant app search** — swipe up, type a few letters, auto-launches on match
- **Text-only home screen** — pin, rename, and reorder your most-used apps
- **Integrated task list** — swipe right for a simple task list with search and reorder
- **Three themes** — System, Light, Dark (pure black AMOLED), and Extra (CRT scanlines and glitch text)
- **Obsidian vault sync** — sync tasks and settings to a local Obsidian vault folder
- **Privacy first** — no accounts, no analytics, no ads, no network calls

## Obsidian vault sync

Enable "Sync with Obsidian vault" in task settings, grant "All files access" in Android Settings, enter your vault folder path, then use **Push to vault** / **Pull from vault** to sync your tasks.

## Download

Download the release APK:

**Last Launcher v1.2.1** — [app-release.apk](build/app/outputs/flutter-apk/app-release.apk) (24.3 MB)

Install the APK on your Android device, then grant "All files access" in Android Settings if you plan to use Obsidian vault sync.

### Building from source

Requires [Nix](https://nixos.org/) with flakes enabled:

```sh
nix develop          # enter dev shell
flutter pub get      # fetch dependencies
flutter build apk --release  # build release APK
```

The release APK will be at `build/app/outputs/flutter-apk/app-release.apk`.
