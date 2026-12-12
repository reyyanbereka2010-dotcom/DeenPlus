<img src="https://github.com/user-attachments/assets/8d1d13d5-f0eb-4949-93fc-bfcf7cbbaf53" alt="Deen+ App Icon" width="120" height="120" align="right">

# Deen+

Offline prayer times, Quran, and Qibla for iPhone. Built with SwiftUI.

**[Join the TestFlight beta](https://testflight.apple.com/join/6vMXUXMy)** · [Recent development](#recent-development)

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

## Recent development

**December 11, 2026 · [Merged into main](https://github.com/reyyanbereka2010-dotcom/DeenPlus/pull/2)**

- Prayer calculation method and Asr preferences now save and carry over to the widget.
- The prayer widget uses the location you selected in the app.
- Quran text uses the bundled Uthmanic font correctly.
- Prayer alerts use a short takbeer; the full adhan is still available in the app.

These changes are in the source code. Check TestFlight for the build currently available to testers.

---

## Features

- **Offline Prayer Times**: Mathematical and astronomical calculations run locally on-device.
- 13 worldwide calculation authorities (ISNA, MWL, Makkah, Egypt, Karachi, Singapore, Dubai, and others), multiple Asr schools (Standard / Hanafi), and high-latitude adjustment rules.
- **Adhan & Notifications**: Local prayer notifications with customizable reminders and custom adhan audio.
- **Complete Holy Quran**:
  - Offline surah reading with Uthmanic Hafs script.
  - Surah audio recitation and background audio playback.
  - Download surahs for full offline access.
  - Verse bookmarks and reading progress tracking.
- **Qibla Finder**
- **Digital Tasbih**: Haptic-feedback dhikr counter
- **Widgets & Live Activities**: Home Screen widgets and Live Activities / Dynamic Island for upcoming prayer times.

---

## Architecture

- **Platform**: iOS 26.5+ (Xcode project deployment target)
- **Language**: Swift 5
- **Framework**: SwiftUI, CoreLocation, UserNotifications, AVFoundation, Combine
- **Architecture**: MVVM with ObservableObject managers
- **Project Structure**: Xcode Synchronized File Groups

---

## Getting Started

**Method 1 — TestFlight (recommended)**

1. Install [TestFlight](https://apps.apple.com/app/testflight/id899247664) from the App Store.
2. Open the public beta link: [https://testflight.apple.com/join/6vMXUXMy](https://testflight.apple.com/join/6vMXUXMy)
3. Install Deen+.

**Method 2 — Build from source**

1. Clone this repository:

   ```bash
   git clone https://github.com/reyyanbereka2010-dotcom/DeenPlus.git
   cd DeenPlus
   ```

2. Open `Deen+.xcodeproj` in Xcode 26.6 or later (the project was last upgraded in Xcode 27.1):

   ```bash
   open "Deen+.xcodeproj"
   ```

3. Select an iOS Simulator or a connected device and hit **Run** (`Cmd + R`). A free or paid Apple Developer account is required to run on a physical device.

**Method 3 — Sideload a GitHub release IPA**

The latest GitHub release is [v1.1.7](https://github.com/reyyanbereka2010-dotcom/DeenPlus/releases/tag/v1.1.7) (September 5, 2026). That IPA is older than the TestFlight build above.

1. Download the IPA from [Releases](https://github.com/reyyanbereka2010-dotcom/DeenPlus/releases).
2. Sideload it using the [SideStore installation guide](https://docs.sidestore.io/docs/installation/install). On iOS 27+, SideInstaller is an option, but it has been less reliable; prefer TestFlight when you can.

---

## License

This project is licensed under the [GNU General Public License v3.0](LICENSE).
