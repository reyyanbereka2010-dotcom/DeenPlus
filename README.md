<div align="center">
  <img src="https://github.com/user-attachments/assets/8d1d13d5-f0eb-4949-93fc-bfcf7cbbaf53" alt="Deen+ app icon" width="120">

  # Deen+

  An offline Islamic prayer and Quran app for iPhone.

  [TestFlight](https://testflight.apple.com/join/6vMXUXMy) · [Releases](https://github.com/reyyanbereka2010-dotcom/DeenPlus/releases) · [Contributing](CONTRIBUTING.md)
</div>

## Overview

Deen+ keeps essential worship tools available on-device. Prayer calculations, Quran reading, recitation downloads, bookmarks, and Qibla direction work without a required server account.

## Features

- Prayer times with 13 calculation authorities, Standard and Hanafi Asr settings, and high-latitude rules.
- Local prayer notifications with configurable reminders and adhan audio.
- Offline Quran reading with Uthmanic Hafs script, recitation playback, downloads, bookmarks, and reading progress.
- Qibla finder with device location and compass support.
- Digital Tasbih with haptic feedback.
- Home-screen widget and Live Activity support for prayer information.
- Appearance customization, including alternate app icon themes.

## Requirements

- macOS with Xcode that supports the deployment target in the project.
- An iPhone running iOS 17.0 or later for the current app target.
- A connected device is required for device-only features such as notifications, location, compass, audio playback, widgets, and Live Activities.

The project does not use a separate package manager, backend, database, or Docker service. Xcode resolves the project dependencies directly.

## Build and run

```bash
git clone https://github.com/reyyanbereka2010-dotcom/DeenPlus.git
cd DeenPlus
xcodebuild -project "Deen+.xcodeproj" -scheme "Deen+" -resolvePackageDependencies
open "Deen+.xcodeproj"
```

In Xcode, choose the `Deen+` scheme and an available simulator or connected device, then press **Run** (`Cmd + R`). The `DeenWidget` scheme builds the widget target separately.

For a local device build and install, use the existing script only when the named device `MiPhone` is connected and trusted:

```bash
./install.sh
```

The script installs the app without launching it. It is not part of automated workspace setup.

## Project structure

| Path | Purpose |
| --- | --- |
| `Deen+/` | Main SwiftUI application, managers, models, views, and bundled resources |
| `DeenWidget/` | Widget extension and prayer widget views |
| `Deen+Tests/` | Offline unit tests for prayer calculations and Quran/Hijri metadata |
| `Deen+.xcodeproj/` | Xcode project, shared schemes, and build configurations |
| `.paradev/` | Repeatable workspace setup configuration |
| `.github/` | CI workflow, release configuration, and release notes template |

The app uses SwiftUI with ObservableObject-based managers. Core frameworks include CoreLocation, UserNotifications, AVFoundation, and Combine.

## Privacy and offline behavior

Prayer calculations and Quran content are designed to run locally. Location is used for location-aware prayer times and Qibla direction. The app requests notification, location, and motion-related access only when the associated feature needs it.

## Releases

Public builds are distributed through [TestFlight](https://testflight.apple.com/join/6vMXUXMy) and the repository’s [GitHub Releases](https://github.com/reyyanbereka2010-dotcom/DeenPlus/releases). See the [release template](.github/RELEASE_TEMPLATE.md) for the expected release notes format.

## License

Deen+ is available under the [MIT License](LICENSE).
