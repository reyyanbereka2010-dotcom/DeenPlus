<div align="center">
  <img src="https://github.com/user-attachments/assets/8d1d13d5-f0eb-4949-93fc-bfcf7cbbaf53" alt="Deen+ App Icon" width="120" height="120">

  # Deen+

  Offline prayer times, Quran, and Qibla for iPhone. Built with SwiftUI.

  [![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

  [TestFlight](https://testflight.apple.com/join/6vMXUXMy) · [Recent development](#recent-development) · [Releases](https://github.com/reyyanbereka2010-dotcom/DeenPlus/releases) · [Contributing](CONTRIBUTING.md)
</div>

The current TestFlight build is **1.2.0 (19)**, uploaded October 3, 2026 (expiring early January 2027).

## Recent development

**December 11, 2026 · [Merged into main](https://github.com/reyyanbereka2010-dotcom/DeenPlus/pull/2)**

- Prayer calculation method and Asr preferences now save and carry over to the widget.
- The prayer widget uses the location you selected in the app.
- Quran text uses the bundled Uthmanic font correctly.
- Prayer alerts use a short takbeer; the full adhan is still available in the app.

These changes are in the source code. Check TestFlight for the build currently available to testers.

## Overview

Deen+ keeps essential worship tools available on-device. Prayer calculations, Quran reading, recitation downloads, bookmarks, and Qibla direction work without a required server account.

## Features

- **Offline Prayer Times**: Mathematical and astronomical calculations run locally on-device with 13 worldwide calculation authorities (ISNA, MWL, Makkah, Egypt, Karachi, Singapore, Dubai, and others), Standard and Hanafi Asr schools, and high-latitude adjustment rules.
- **Adhan & Notifications**: Local prayer notifications with customizable reminders and custom adhan audio.
- **Complete Holy Quran**:
  - Offline surah reading with Uthmanic Hafs script.
  - Surah audio recitation and background audio playback.
  - Download surahs and translations for full offline access.
  - Verse bookmarks and reading progress tracking.
- **Qibla Finder**: Device location and compass support.
- **Digital Tasbih**: Haptic-feedback dhikr counter.
- **Widgets & Live Activities**: Home Screen widgets and Live Activities / Dynamic Island for upcoming prayer times.
- **Appearance Customization**: Theme options and alternate app icons.

## Requirements & Architecture

- **Platform**: iOS 17.0+ (aligned across `Deen+` and `DeenWidget` targets)
- **Toolchain**: macOS with Xcode 26.6 or later (project last upgraded in Xcode 27.1), Swift 5
- **Frameworks**: SwiftUI, CoreLocation, UserNotifications, AVFoundation, Combine
- **Architecture**: MVVM with `ObservableObject` managers and Xcode Synchronized File Groups
- **Device Requirements**: A connected device is required for device-only features such as notifications, location, compass, audio playback, widgets, and Live Activities.

The project does not use a separate package manager, backend, database, or Docker service. Xcode resolves the project dependencies directly.

## Getting Started

### Method 1 — TestFlight (recommended)

1. Install [TestFlight](https://apps.apple.com/app/testflight/id899247664) from the App Store.
2. Open the public beta link: [https://testflight.apple.com/join/6vMXUXMy](https://testflight.apple.com/join/6vMXUXMy).
3. Install Deen+.

This is the current beta (version 1.2.0, build 19). TestFlight builds expire 90 days after upload, so this build remains installable into early January 2027.

### Method 2 — Build from source

1. Clone this repository and resolve Xcode package dependencies:

   ```bash
   git clone https://github.com/reyyanbereka2010-dotcom/DeenPlus.git
   cd DeenPlus
   xcodebuild -project "Deen+.xcodeproj" -scheme "Deen+" -resolvePackageDependencies
   open "Deen+.xcodeproj"
   ```

2. In Xcode, select the `Deen+` scheme and an available iOS Simulator or connected device, then press **Run** (`Cmd + R`). A free or paid Apple Developer account is required to run on a physical device. The `DeenWidget` scheme builds the widget extension separately.
3. For a local device build and install, use the existing script only when the named device `MiPhone` is connected and trusted:

   ```bash
   ./install.sh
   ```

   The script installs the app without launching it. It is not part of automated workspace setup.

### Method 3 — Sideload a GitHub release IPA

The latest GitHub release is [v1.1.7](https://github.com/reyyanbereka2010-dotcom/DeenPlus/releases/tag/v1.1.7) (September 5, 2026). That IPA is older than the TestFlight build above.

1. Download the IPA from [Releases](https://github.com/reyyanbereka2010-dotcom/DeenPlus/releases).
2. Sideload it using the [SideStore installation guide](https://docs.sidestore.io/docs/installation/install). On iOS 27+, SideInstaller is an option, but it has been less reliable; prefer TestFlight when you can.

## Project Structure

| Path | Purpose |
| --- | --- |
| `Deen+/` | Main SwiftUI application, managers, models, views, and bundled resources |
| `DeenWidget/` | Widget extension and prayer widget views |
| `Deen+Tests/` | Offline unit tests for prayer calculations and Quran/Hijri metadata |
| `Deen+.xcodeproj/` | Xcode project, shared schemes, and build configurations |
| `.paradev/` | Repeatable workspace setup configuration |
| `.github/` | CI workflow, release configuration, and release notes template |

## Privacy and Offline Behavior

Prayer calculations and Quran content are designed to run locally. Location is used for location-aware prayer times and Qibla direction. The app requests notification, location, and motion-related access only when the associated feature needs it.

## Releases

Public builds are distributed through [TestFlight](https://testflight.apple.com/join/6vMXUXMy) and the repository’s [GitHub Releases](https://github.com/reyyanbereka2010-dotcom/DeenPlus/releases). See the [release template](.github/RELEASE_TEMPLATE.md) for the expected release notes format.

## License

This project is licensed under the [GNU General Public License v3.0](LICENSE).
