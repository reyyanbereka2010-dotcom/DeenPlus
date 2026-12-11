//
//  NotificationManager.swift
//  Deen+
//
//  Created by Reyyan Bereka on 7/22/26.
//

import Foundation
import UserNotifications
import AVFoundation
import AudioToolbox
import CoreHaptics
import SwiftUI

// MARK: - Notification Sound Options

enum NotificationSoundOption: String, CaseIterable, Identifiable, Sendable {
    case adhanTakbeer = "adhan_takbeer"
    case adhanFull = "adhan_full"
    case defaultChime = "default_chime"
    case silent = "silent"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .adhanTakbeer:
            return "Takbeer Alert (26s)"
        case .adhanFull:
            return "Full Adhan in app"
        case .defaultChime:
            return "Standard iOS Tone"
        case .silent:
            return "Silent (Vibrate Only)"
        }
    }

    var subtitle: String {
        switch self {
        case .adhanTakbeer:
            return "Opening Takbeerat (lock-screen notification compliant)"
        case .adhanFull:
            return "Full adhan in app; notifications use the 26-second takbeer"
        case .defaultChime:
            return "Default iOS notification chime"
        case .silent:
            return "Vibration only without alert tone"
        }
    }

    var soundFileName: String? {
        switch self {
        case .adhanTakbeer:
            return "adhan_takbeer.caf"
        case .adhanFull:
            return "adhan.caf"
        case .defaultChime, .silent:
            return nil
        }
    }
}

class NotificationManager {
    private let prayerIdentifiers: [String] = ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"]

    // MARK: - Test Notification

    /// Schedules a test prayer notification to fire after a short delay (default 3 seconds).
    /// This allows testing the chosen sound (Takbeer / Adhan / Chime), lock screen banner, and haptics.
    func sendTestNotification(
        delay: TimeInterval = 3,
        completion: @escaping (Bool, String?) -> Void
    ) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { [weak self] settings in
            guard let self = self else { return }

            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                self.scheduleTestRequest(delay: delay, completion: completion)
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                    if granted {
                        self.scheduleTestRequest(delay: delay, completion: completion)
                    } else {
                        DispatchQueue.main.async {
                            completion(false, "Notification permission was not granted.")
                        }
                    }
                }
            case .denied:
                DispatchQueue.main.async {
                    completion(false, "Notifications are disabled in iOS Settings. Please enable them to receive prayer alerts.")
                }
            @unknown default:
                self.scheduleTestRequest(delay: delay, completion: completion)
            }
        }
    }

    private func scheduleTestRequest(delay: TimeInterval, completion: @escaping (Bool, String?) -> Void) {
        let content = UNMutableNotificationContent()
        content.title = "Test Prayer Alert"
        content.body = "Allahu Akbar — Notifications and audio are working properly."

        let defaults = UserDefaults.standard
        let soundRaw = defaults.string(forKey: notificationSoundKey) ?? NotificationSoundOption.adhanTakbeer.rawValue
        let soundOption = NotificationSoundOption(rawValue: soundRaw) ?? .adhanTakbeer

        switch soundOption {
        case .adhanTakbeer:
            content.sound = UNNotificationSound(named: UNNotificationSoundName("adhan_takbeer.caf"))
        case .adhanFull:
            content.sound = UNNotificationSound(named: UNNotificationSoundName("adhan_takbeer.caf"))
        case .defaultChime:
            content.sound = .default
        case .silent:
            content.sound = nil
        }

        content.categoryIdentifier = "prayerReminder"

        // Cancel any previous test notification request first
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["TestPrayerNotification"])

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, delay), repeats: false)
        let request = UNNotificationRequest(
            identifier: "TestPrayerNotification",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(false, error.localizedDescription)
                } else {
                    completion(true, nil)
                }
            }
        }
    }

    // MARK: - In-App Athan & Haptic Support

    /// UserDefaults key for enabling/disabling in-app athan haptic feedback.
    /// Default value: true
    private let athaanHapticEnabledKey = "athaanHapticEnabled"
    private let notificationSoundKey = "notificationSoundOption"

    /// AVAudioPlayer instance for playing athan sound in-app or preview.
    private var audioPlayer: AVAudioPlayer?

    /// Core Haptics engine instance.
    private var hapticEngine: CHHapticEngine?

    /// Indicates whether Core Haptics is available and initialized.
    private var hapticsAvailable = false

    /// Shared instance for singleton pattern.
    static let shared = NotificationManager()

    private init() {
        prepareHaptics()
    }

    // MARK: - Public Methods

    /// Request notification permission from the user.
    func requestPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(
                options: [.alert, .sound, .badge]
            ) { granted, error in
                #if DEBUG
                if granted {
                    print("Notifications allowed")
                } else {
                    print("Notifications denied")
                }
                #endif
            }
    }

    /// Cancel all scheduled prayer notifications.
    func cancelPrayerNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: prayerIdentifiers)
    }

    /// Schedule prayer notifications based on provided prayer times and user preferences.
    func schedulePrayerNotifications(
        prayerTimes: PrayerTimes
    ) {
        let defaults = UserDefaults.standard
        let masterEnabled = defaults.bool(forKey: "prayerNotificationsEnabled")
        guard masterEnabled else { return }

        let fajrOn = defaults.object(forKey: "notif_fajr") as? Bool ?? true
        let dhuhrOn = defaults.object(forKey: "notif_dhuhr") as? Bool ?? true
        let asrOn = defaults.object(forKey: "notif_asr") as? Bool ?? true
        let maghribOn = defaults.object(forKey: "notif_maghrib") as? Bool ?? true
        let ishaOn = defaults.object(forKey: "notif_isha") as? Bool ?? true

        let prayers = [
            ("Fajr", prayerTimes.fajr, fajrOn),
            ("Dhuhr", prayerTimes.dhuhr, dhuhrOn),
            ("Asr", prayerTimes.asr, asrOn),
            ("Maghrib", prayerTimes.maghrib, maghribOn),
            ("Isha", prayerTimes.isha, ishaOn)
        ]

        // Remove old prayer notifications first (only ours)
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: prayerIdentifiers)

        for prayer in prayers where prayer.2 {
            schedule(name: prayer.0, time: prayer.1)
        }
    }

    /// Handle an athan notification firing while the app is in the foreground.
    ///
    /// - Parameter prayer: The name of the prayer to handle.
    public func handleForegroundAthan(for prayer: String) {
        let defaults = UserDefaults.standard
        let hapticEnabled = defaults.object(forKey: athaanHapticEnabledKey) as? Bool ?? true
        let soundRaw = defaults.string(forKey: notificationSoundKey) ?? NotificationSoundOption.adhanTakbeer.rawValue
        let soundOption = NotificationSoundOption(rawValue: soundRaw) ?? .adhanTakbeer

        // Play athan sound in-app
        playAthanSound(option: soundOption)

        // Provide haptic feedback if enabled
        if hapticEnabled {
            triggerHapticFeedback()
        }
    }

    // MARK: - Sound Preview Methods

    /// Play a preview of the selected notification sound.
    public func playPreview(for option: NotificationSoundOption) {
        stopPreview()

        switch option {
        case .adhanTakbeer, .adhanFull:
            playAthanSound(option: option)
        case .defaultChime:
            AudioServicesPlaySystemSound(1005)
        case .silent:
            triggerHapticFeedback()
        }
    }

    /// Stop playing audio preview.
    public func stopPreview() {
        audioPlayer?.stop()
        audioPlayer = nil
    }

    /// Returns whether audio is currently playing in preview.
    public var isPreviewPlaying: Bool {
        return audioPlayer?.isPlaying ?? false
    }

    // MARK: - Private Methods

    private func prayerMessage(for prayer: String) -> String {
        switch prayer {
        case "Fajr":
            return "Start your day with remembrance of Allah."
        case "Dhuhr":
            return "Take a moment to reconnect with Allah."
        case "Asr":
            return "Pause and make time for Salah."
        case "Maghrib":
            return "The sun has set. It is time for prayer."
        case "Isha":
            return "End your day with prayer and gratitude."
        default:
            return "It is time for Salah."
        }
    }

    private func schedule(
        name: String,
        time: String
    ) {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm"

        let cleanTime = time.components(separatedBy: " ").first ?? time

        var date = formatter.date(from: cleanTime)
        if date == nil {
            formatter.dateFormat = "H:mm"
            date = formatter.date(from: cleanTime)
        }

        guard let validDate = date else { return }

        let calendar = Calendar.current
        let components = calendar.dateComponents(
            [.hour, .minute],
            from: validDate
        )

        let content = UNMutableNotificationContent()
        content.title = "\(name) Prayer Time"
        content.body = prayerMessage(for: name)

        let defaults = UserDefaults.standard
        let soundRaw = defaults.string(forKey: notificationSoundKey) ?? NotificationSoundOption.adhanTakbeer.rawValue
        let soundOption = NotificationSoundOption(rawValue: soundRaw) ?? .adhanTakbeer

        switch soundOption {
        case .adhanTakbeer:
            content.sound = UNNotificationSound(named: UNNotificationSoundName("adhan_takbeer.caf"))
        case .adhanFull:
            content.sound = UNNotificationSound(named: UNNotificationSoundName("adhan_takbeer.caf"))
        case .defaultChime:
            content.sound = .default
        case .silent:
            content.sound = nil
        }

        content.categoryIdentifier = "prayerReminder"

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: true
        )

        let request = UNNotificationRequest(
            identifier: name,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Haptic & Audio Playback

    /// Prepare Core Haptics engine if available.
    private func prepareHaptics() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            hapticsAvailable = false
            return
        }

        do {
            hapticEngine = try CHHapticEngine()
            try hapticEngine?.start()
            hapticsAvailable = true
        } catch {
            #if DEBUG
            print("Failed to start haptic engine: \(error.localizedDescription)")
            #endif
            hapticsAvailable = false
        }
    }

    /// Trigger haptic feedback using Core Haptics if available, otherwise fallback to vibration.
    private func triggerHapticFeedback() {
        if hapticsAvailable, let engine = hapticEngine {
            let sharpEvent = CHHapticEvent(eventType: .hapticTransient,
                                           parameters: [],
                                           relativeTime: 0)
            let continuousEvent = CHHapticEvent(eventType: .hapticContinuous,
                                                parameters: [],
                                                relativeTime: 0.1,
                                                duration: 1.0)
            do {
                let pattern = try CHHapticPattern(events: [sharpEvent, continuousEvent], parameters: [])
                let player = try engine.makePlayer(with: pattern)
                try player.start(atTime: 0)
            } catch {
                #if DEBUG
                print("Failed to play haptic pattern: \(error.localizedDescription)")
                #endif
                AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
            }
        } else {
            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        }
    }

    /// Play the athan/sound in-app using AVAudioPlayer.
    private func playAthanSound(option: NotificationSoundOption) {
        guard let soundFile = option.soundFileName else {
            if option == .defaultChime {
                AudioServicesPlaySystemSound(1005)
            }
            return
        }

        let name = (soundFile as NSString).deletingPathExtension
        let ext = (soundFile as NSString).pathExtension

        guard let url = Bundle.main.url(forResource: name, withExtension: ext) ??
                        Bundle.main.url(forResource: name, withExtension: ext, subdirectory: nil) ??
                        (FileManager.default.fileExists(atPath: soundFile) ? URL(fileURLWithPath: soundFile) : nil) else {
            #if DEBUG
            print("Audio sound file '\(soundFile)' not found.")
            #endif
            return
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
        } catch {
            #if DEBUG
            print("Failed to play sound: \(error.localizedDescription)")
            #endif
        }
    }
}
