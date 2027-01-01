/**
 * [INPUT]: depends on SwiftUI, PrayerManager, DeenColor, DeenType, and all primary tab views
 * [OUTPUT]: exports TabItemType, ContentView, and CustomBottomMenuBar
 * [POS]: root tab container under Deen+/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum TabItemType: Int, CaseIterable, Identifiable {
    case home = 0
    case prayer = 1
    case quran = 2
    case duas = 3
    case qibla = 4
    case tasbih = 5
    case settings = 6

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .prayer: return "Prayers"
        case .quran: return "Quran"
        case .duas: return "Duas"
        case .qibla: return "Qibla"
        case .tasbih: return "Tasbih"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .prayer: return "clock.fill"
        case .quran: return "book.fill"
        case .duas: return "hands.sparkles.fill"
        case .qibla: return "location.north.fill"
        case .tasbih: return "circle.circle.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var prayerManager: PrayerManager
    @State private var selectedTab = 0
    @AppStorage("menuBarStyle") private var menuBarStyle: String = "bar"
    @AppStorage("hasCompletedOnboardingV1") private var hasCompletedOnboarding: Bool = false
    @State private var showOnboarding: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case 0:
                    HomeView(selectedTab: $selectedTab)
                case 1:
                    PrayerTimesView()
                case 2:
                    QuranView()
                case 3:
                    DailyDuasView()
                case 4:
                    QiblaView()
                case 5:
                    TasbihView()
                case 6:
                    SettingsView()
                default:
                    HomeView(selectedTab: $selectedTab)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(DeenColor.canvas)

            CustomBottomMenuBar(
                selectedTab: $selectedTab,
                style: menuBarStyle
            )
        }
        .background(DeenColor.canvas.ignoresSafeArea())
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .sheet(isPresented: $showOnboarding) {
            OnboardingSheetView(isPresented: $showOnboarding)
        }
        .onAppear {
            guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil else {
                return
            }
            prayerManager.updatePrayerLiveActivity()
            if !hasCompletedOnboarding {
                showOnboarding = true
            }
        }
    }
}

// MARK: - Bottom Navigation Bar

struct CustomBottomMenuBar: View {
    @Binding var selectedTab: Int
    let style: String
    @AppStorage("menuBarHaptics") private var menuBarHaptics: Bool = true

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabItemType.allCases) { item in
                let isSelected = selectedTab == item.rawValue

                Button {
                    if menuBarHaptics {
                        #if canImport(UIKit)
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        #endif
                    }
                    selectedTab = item.rawValue
                } label: {
                    VStack(spacing: 6) {
                        Rectangle()
                            .fill(isSelected ? DeenColor.terracotta : Color.clear)
                            .frame(width: 24, height: 2)

                        Image(systemName: item.icon)
                            .font(DeenType.heading(isSelected ? .bold : .regular))
                            .foregroundStyle(isSelected ? DeenColor.terracotta : DeenColor.ink)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 4)
        .background(DeenColor.surface.ignoresSafeArea(edges: .bottom))
    }
}
