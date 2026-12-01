//
//  MuslimPrayerApp.swift
//  MuslimPrayer
//
//  Created by Reyyan Bereka on 7/16/26.
//
import SwiftUI
import UserNotifications
import AVFoundation

@main
struct Deen_App: App {

    @AppStorage("appTheme")
    private var appTheme = "System"
    @AppStorage("appAccentColor")
    private var appAccentColor = "terracotta"

    private var accentColor: Color {
        DeenColor.terracotta
    }

    private var isRunningTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var locationManager = LocationManager()
    @StateObject private var qiblaManager = QiblaManager()
    @StateObject private var prayerManager = PrayerManager()

    init() {
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil else {
            return
        }
        BackgroundTaskManager.shared.registerBackgroundTasks()
        NotificationManager.shared.requestPermission()
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, policy: .longFormAudio, options: [])
        } catch {
            // Silently continue
        }
    }

    var body: some Scene {

        WindowGroup {

            ContentView()
                .environmentObject(prayerManager)
                .environmentObject(locationManager)
                .environmentObject(qiblaManager)
                .preferredColorScheme(colorScheme)
                .tint(accentColor)
                .onChange(of: scenePhase) { _, newPhase in
                    guard !isRunningTests else { return }
                    if newPhase == .active {
                        prayerManager.updatePrayerLiveActivity()
                    } else if newPhase == .background {
                        prayerManager.updatePrayerLiveActivity()
                        BackgroundTaskManager.shared.scheduleAllTasks()
                    }
                }

        }

    }

    private var colorScheme: ColorScheme? {

        switch appTheme {

        case "Light":
            return .light

        case "Dark":
            return .dark

        default:
            return nil

        }

    }

}
