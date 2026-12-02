/**
 * [INPUT]: depends on SwiftUI, LocationManager, PrayerManager, Reciter, DeenColor, DeenType
 * [OUTPUT]: exports OnboardingSheetView for initial app setup
 * [POS]: onboarding sheet under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct OnboardingSheetView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var prayerManager: PrayerManager

    @AppStorage("hasCompletedOnboardingV1") private var hasCompletedOnboarding: Bool = false
    @AppStorage("selectedQuranReciter") private var selectedQuranReciter: String = Reciter.alafasy.rawValue
    @AppStorage("prayerNotificationsEnabled") private var prayerNotificationsEnabled: Bool = false

    @State private var currentStep: Int = 0
    @State private var locationGranted: Bool = false
    @State private var notificationsGranted: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if currentStep == 0 {
                    welcomeStepView
                } else {
                    setupStepView
                }

                Spacer(minLength: 16)

                VStack(spacing: 12) {
                    Button {
                        triggerHaptic()
                        if currentStep == 0 {
                            currentStep = 1
                        } else {
                            completeOnboarding()
                        }
                    } label: {
                        Text(currentStep == 0 ? "Continue" : "Get Started")
                            .font(DeenType.body(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(DeenColor.terracotta)
                            .foregroundStyle(DeenColor.onTerracotta)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    if currentStep == 1 {
                        Button("Skip for Now") {
                            triggerHaptic()
                            completeOnboarding()
                        }
                        .font(DeenType.body(.regular))
                        .foregroundStyle(DeenColor.ink)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .background(DeenColor.canvas.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if currentStep == 0 {
                        Button("Skip") {
                            triggerHaptic()
                            completeOnboarding()
                        }
                        .font(DeenType.body(.regular))
                        .foregroundStyle(DeenColor.ink)
                    }
                }
            }
        }
    }

    private var welcomeStepView: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Welcome to Deen+")
                        .font(DeenType.display(.bold))
                        .foregroundStyle(DeenColor.ink)

                    Text("Offline prayer times, Quran, Qibla, and daily duas.")
                        .font(DeenType.body(.regular))
                        .foregroundStyle(DeenColor.ink)
                }
                .padding(.top, 24)

                VStack(spacing: 12) {
                    OnboardingFeatureRow(icon: "clock.fill", title: "Accurate Prayer Times")
                    OnboardingFeatureRow(icon: "book.fill", title: "Holy Quran Reader")
                    OnboardingFeatureRow(icon: "location.north.fill", title: "Precision Qibla Finder")
                    OnboardingFeatureRow(icon: "hands.sparkles.fill", title: "Daily Duas & Tasbih")
                }
            }
            .padding(.horizontal, 24)
        }
    }

    private var setupStepView: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Quick Setup")
                        .font(DeenType.display(.bold))
                        .foregroundStyle(DeenColor.ink)

                    Text("Configure location, alerts, and preferred reciter.")
                        .font(DeenType.body(.regular))
                        .foregroundStyle(DeenColor.ink)
                }
                .padding(.top, 24)

                VStack(spacing: 12) {
                    setupActionCard(
                        icon: "location.fill",
                        title: "Location Access",
                        actionTitle: locationGranted ? "Enabled" : "Allow",
                        isCompleted: locationGranted
                    ) {
                        locationManager.requestLocation()
                        locationGranted = true
                    }

                    setupActionCard(
                        icon: "bell.fill",
                        title: "Prayer Notifications",
                        actionTitle: notificationsGranted ? "Enabled" : "Allow",
                        isCompleted: notificationsGranted
                    ) {
                        NotificationManager.shared.requestPermission()
                        prayerNotificationsEnabled = true
                        notificationsGranted = true
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            Image(systemName: "person.wave.2.fill")
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.terracotta)
                            Text("Quran Reciter")
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.ink)
                        }

                        Picker("Reciter", selection: $selectedQuranReciter) {
                            ForEach(Reciter.allCases) { reciter in
                                Text(reciter.displayName).tag(reciter.rawValue)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(DeenColor.terracotta)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .padding(.horizontal, 24)
        }
    }

    private func setupActionCard(
        icon: String,
        title: String,
        actionTitle: String,
        isCompleted: Bool,
        action: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(DeenType.body(.bold))
                .foregroundStyle(DeenColor.terracotta)
                .frame(width: 28)

            Text(title)
                .font(DeenType.body(.bold))
                .foregroundStyle(DeenColor.ink)

            Spacer()

            Button(actionTitle) {
                triggerHaptic()
                action()
            }
            .font(DeenType.label(.bold))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isCompleted ? DeenColor.canvas : DeenColor.terracotta)
            .foregroundStyle(isCompleted ? DeenColor.terracotta : DeenColor.onTerracotta)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func completeOnboarding() {
        hasCompletedOnboarding = true
        isPresented = false
    }

    private func triggerHaptic() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }
}

struct OnboardingFeatureRow: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(DeenType.heading(.bold))
                .foregroundStyle(DeenColor.terracotta)
                .frame(width: 32)

            Text(title)
                .font(DeenType.body(.bold))
                .foregroundStyle(DeenColor.ink)

            Spacer()
        }
        .padding(16)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
