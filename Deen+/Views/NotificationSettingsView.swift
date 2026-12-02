/**
 * [INPUT]: depends on SwiftUI, UserNotifications, PrayerManager, NotificationManager, DeenColor, DeenType
 * [OUTPUT]: exports NotificationSettingsView
 * [POS]: prayer alerts and notification sound preferences under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
import UserNotifications
#if canImport(UIKit)
import UIKit
#endif

struct NotificationSettingsView: View {
    @EnvironmentObject var prayerManager: PrayerManager
    @State private var permissionStatus: UNAuthorizationStatus = .notDetermined

    @AppStorage("prayerNotificationsEnabled")
    private var masterEnabled: Bool = false

    @AppStorage("notif_fajr") private var fajrEnabled: Bool = true
    @AppStorage("notif_dhuhr") private var dhuhrEnabled: Bool = true
    @AppStorage("notif_asr") private var asrEnabled: Bool = true
    @AppStorage("notif_maghrib") private var maghribEnabled: Bool = true
    @AppStorage("notif_isha") private var ishaEnabled: Bool = true

    @AppStorage("notificationSoundOption")
    private var notificationSoundOption: String = NotificationSoundOption.adhanTakbeer.rawValue

    @AppStorage("athaanHapticEnabled") private var athaanHapticEnabled: Bool = false

    @State private var previewingOption: NotificationSoundOption? = nil
    @State private var isSendingTest = false
    @State private var testSent = false
    @State private var testErrorMessage: String? = nil
    @State private var showTestErrorAlert = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                Text("Status")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)

                VStack(spacing: 12) {
                    HStack {
                        Text("Authorization")
                            .font(DeenType.body(.regular))
                            .foregroundStyle(DeenColor.ink)
                        Spacer()
                        Text(textForStatus(permissionStatus))
                            .font(DeenType.body(.bold))
                            .foregroundStyle(DeenColor.terracotta)
                    }

                    Toggle("Enable Prayer Notifications", isOn: $masterEnabled)
                        .font(DeenType.body(.regular))
                        .tint(DeenColor.terracotta)
                        .onChange(of: masterEnabled) { _, newValue in
                            if newValue {
                                NotificationManager.shared.requestPermission()
                                NotificationManager.shared.schedulePrayerNotifications(prayerTimes: prayerManager.prayerTimes)
                                refreshAuthorizationStatus()
                            } else {
                                NotificationManager.shared.cancelPrayerNotifications()
                            }
                        }

                    Button {
                        triggerTestNotification()
                    } label: {
                        HStack {
                            Text(isSendingTest ? "Scheduling Test..." : "Send Test Notification")
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.onTerracotta)
                            Spacer()
                            if testSent {
                                Text("Scheduled")
                                    .font(DeenType.label(.bold))
                                    .foregroundStyle(DeenColor.onTerracotta)
                            }
                        }
                        .padding(14)
                        .background(DeenColor.terracotta)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(isSendingTest)
                }
                .padding(16)
                .background(DeenColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                Text("Notification Sound")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)

                VStack(spacing: 8) {
                    ForEach(NotificationSoundOption.allCases) { option in
                        let isSelected = notificationSoundOption == option.rawValue
                        HStack(spacing: 12) {
                            Text(option.displayName)
                                .font(DeenType.body(isSelected ? .bold : .regular))
                                .foregroundStyle(isSelected ? DeenColor.terracotta : DeenColor.ink)

                            Spacer()

                            if option.soundFileName != nil || option == .defaultChime {
                                Button {
                                    togglePreview(for: option)
                                } label: {
                                    Image(systemName: previewingOption == option ? "stop.fill" : "play.fill")
                                        .font(DeenType.body(.bold))
                                        .foregroundStyle(DeenColor.terracotta)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(previewingOption == option ? "Stop audio preview" : "Play preview for \(option.displayName)")
                            }

                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(DeenType.body(.bold))
                                    .foregroundStyle(DeenColor.terracotta)
                            }
                        }
                        .padding(16)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .contentShape(Rectangle())
                        .onTapGesture {
                            notificationSoundOption = option.rawValue
                            updateNotifications()
                        }
                    }
                }

                Text("Prayers")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)

                VStack(spacing: 12) {
                    Toggle("Fajr", isOn: $fajrEnabled)
                    Toggle("Dhuhr", isOn: $dhuhrEnabled)
                    Toggle("Asr", isOn: $asrEnabled)
                    Toggle("Maghrib", isOn: $maghribEnabled)
                    Toggle("Isha", isOn: $ishaEnabled)
                    Toggle("Athan Haptic Feedback", isOn: $athaanHapticEnabled)
                }
                .font(DeenType.body(.regular))
                .tint(DeenColor.terracotta)
                .padding(16)
                .background(DeenColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .disabled(!masterEnabled)
                .onChange(of: fajrEnabled) { _, _ in updateNotifications() }
                .onChange(of: dhuhrEnabled) { _, _ in updateNotifications() }
                .onChange(of: asrEnabled) { _, _ in updateNotifications() }
                .onChange(of: maghribEnabled) { _, _ in updateNotifications() }
                .onChange(of: ishaEnabled) { _, _ in updateNotifications() }

                VStack(spacing: 8) {
                    Button {
                        NotificationManager.shared.requestPermission()
                        refreshAuthorizationStatus()
                    } label: {
                        actionRow("Request Permission")
                    }
                    .buttonStyle(.plain)

                    Button {
                        NotificationManager.shared.cancelPrayerNotifications()
                    } label: {
                        actionRow("Reset Pending Notifications")
                    }
                    .buttonStyle(.plain)

                    Button {
                        openSystemSettings()
                    } label: {
                        actionRow("Open System Settings")
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(DeenColor.canvas.ignoresSafeArea())
        .navigationTitle("Notifications")
        .onAppear { refreshAuthorizationStatus() }
        .onDisappear {
            NotificationManager.shared.stopPreview()
            previewingOption = nil
        }
        .alert("Notification Permission", isPresented: $showTestErrorAlert) {
            Button("Open iOS Settings") { openSystemSettings() }
            Button("OK", role: .cancel) {}
        } message: {
            Text(testErrorMessage ?? "Please enable notifications in iOS Settings.")
        }
    }

    private func actionRow(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(DeenType.body(.bold))
                .foregroundStyle(DeenColor.terracotta)
            Spacer()
        }
        .padding(16)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func triggerTestNotification() {
        isSendingTest = true
        testSent = false
        NotificationManager.shared.sendTestNotification(delay: 3) { success, errorMessage in
            isSendingTest = false
            if success {
                testSent = true
                refreshAuthorizationStatus()
                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                    testSent = false
                }
            } else if let error = errorMessage {
                testErrorMessage = error
                showTestErrorAlert = true
            }
        }
    }

    private func togglePreview(for option: NotificationSoundOption) {
        if previewingOption == option {
            NotificationManager.shared.stopPreview()
            previewingOption = nil
        } else {
            previewingOption = option
            NotificationManager.shared.playPreview(for: option)
        }
    }

    private func updateNotifications() {
        if masterEnabled {
            NotificationManager.shared.schedulePrayerNotifications(prayerTimes: prayerManager.prayerTimes)
        }
    }

    private func refreshAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                permissionStatus = settings.authorizationStatus
            }
        }
    }

    private func openSystemSettings() {
        #if canImport(UIKit)
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
        #endif
    }

    private func textForStatus(_ status: UNAuthorizationStatus) -> String {
        switch status {
        case .notDetermined: return "Not Determined"
        case .denied: return "Denied"
        case .authorized: return "Authorized"
        case .provisional: return "Provisional"
        case .ephemeral: return "Ephemeral"
        @unknown default: return "Unknown"
        }
    }
}
