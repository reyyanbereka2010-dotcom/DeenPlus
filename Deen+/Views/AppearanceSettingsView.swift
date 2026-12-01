/**
 * [INPUT]: depends on SwiftUI, ReaderTheme, DeenColor, DeenType
 * [OUTPUT]: exports AppearanceSettingsView
 * [POS]: appearance and reader typography preferences under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

struct AppearanceSettingsView: View {
    @AppStorage("appTheme") private var appTheme: String = "System"
    @AppStorage("menuBarHaptics") private var menuBarHaptics: Bool = true
    @AppStorage("quranReadingTheme") private var quranReadingTheme: String = "standard"
    @AppStorage("quranArabicFontSize") private var quranArabicFontSize: Double = 26
    @AppStorage("quranTranslationFontSize") private var quranTranslationFontSize: Double = 16
    @AppStorage("quranShowTranslation") private var showTranslation: Bool = true
    @AppStorage("quranKeepScreenAwake") private var keepScreenAwake: Bool = true

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                Text("Color Mode")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)

                HStack(spacing: 8) {
                    themeCard(title: "System", value: "System")
                    themeCard(title: "Light", value: "Light")
                    themeCard(title: "Dark", value: "Dark")
                }

                Text("Accent")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)

                HStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(DeenColor.terracotta)
                        .frame(width: 28, height: 28)
                    Text("Terracotta")
                        .font(DeenType.body(.bold))
                        .foregroundStyle(DeenColor.ink)
                    Spacer()
                }
                .padding(16)
                .background(DeenColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                Text("Reader Preview")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)

                VStack(spacing: 12) {
                    Text("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ")
                        .font(DeenType.arabic(CGFloat(quranArabicFontSize)))
                        .foregroundStyle(DeenColor.ink)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)

                    if showTranslation {
                        Text("In the name of Allah, the Entirely Merciful, the Especially Merciful.")
                            .font(DeenType.body(.regular))
                            .foregroundStyle(DeenColor.ink)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(16)
                .background(DeenColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Arabic Size")
                            .font(DeenType.body(.regular))
                            .foregroundStyle(DeenColor.ink)
                        Spacer()
                        Text("\(Int(quranArabicFontSize)) pt")
                            .font(DeenType.body(.bold))
                            .foregroundStyle(DeenColor.terracotta)
                    }
                    Slider(value: $quranArabicFontSize, in: 18...38, step: 2)
                        .tint(DeenColor.terracotta)

                    HStack {
                        Text("Translation Size")
                            .font(DeenType.body(.regular))
                            .foregroundStyle(DeenColor.ink)
                        Spacer()
                        Text("\(Int(quranTranslationFontSize)) pt")
                            .font(DeenType.body(.bold))
                            .foregroundStyle(DeenColor.terracotta)
                    }
                    Slider(value: $quranTranslationFontSize, in: 13...24, step: 1)
                        .tint(DeenColor.terracotta)
                }
                .padding(16)
                .background(DeenColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(spacing: 12) {
                    Toggle("Show English Translation", isOn: $showTranslation)
                        .font(DeenType.body(.regular))
                        .tint(DeenColor.terracotta)

                    Toggle("Keep Screen Awake in Reader", isOn: $keepScreenAwake)
                        .font(DeenType.body(.regular))
                        .tint(DeenColor.terracotta)

                    Toggle("Navigation Haptics", isOn: $menuBarHaptics)
                        .font(DeenType.body(.regular))
                        .tint(DeenColor.terracotta)
                }
                .padding(16)
                .background(DeenColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(DeenColor.canvas.ignoresSafeArea())
        .navigationTitle("Appearance")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func themeCard(title: String, value: String) -> some View {
        let isSelected = appTheme == value
        return Button {
            appTheme = value
        } label: {
            Text(title)
                .font(DeenType.body(isSelected ? .bold : .regular))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(isSelected ? DeenColor.terracotta : DeenColor.surface)
                .foregroundStyle(isSelected ? DeenColor.onTerracotta : DeenColor.ink)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
