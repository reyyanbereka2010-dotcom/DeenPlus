/**
 * [INPUT]: depends on SwiftUI, DeenColor, DeenType
 * [OUTPUT]: exports DhikrPreset and TasbihView
 * [POS]: digital tasbih counter tab under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct DhikrPreset: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    let arabic: String
    let transliteration: String
    let translation: String
    let defaultTarget: Int
    var isCustom: Bool = false
}

struct TasbihView: View {
    @AppStorage("tasbih_total_count") private var totalCount: Int = 0
    @AppStorage("tasbih_haptic_feedback") private var hapticFeedbackEnabled: Bool = true
    @AppStorage("custom_dhikrs_json_v1") private var rawCustomDhikrs: String = "[]"

    @State private var currentCount: Int = 0
    @State private var targetCount: Int = 33
    @State private var selectedPresetIndex: Int = 0
    @State private var showResetConfirmation: Bool = false
    @State private var showAddCustomSheet: Bool = false

    @State private var newTransliteration: String = ""
    @State private var newArabic: String = ""
    @State private var newTranslation: String = ""
    @State private var newTarget: Int = 33

    private let defaultPresets: [DhikrPreset] = [
        DhikrPreset(arabic: "سُبْحَانَ ٱللَّٰهِ", transliteration: "SubhanAllah", translation: "Glory be to Allah", defaultTarget: 33),
        DhikrPreset(arabic: "ٱلْحَمْدُ لِلَّٰهِ", transliteration: "Alhamdulillah", translation: "Praise be to Allah", defaultTarget: 33),
        DhikrPreset(arabic: "ٱللَّٰهُ أَكْبَرُ", transliteration: "Allahu Akbar", translation: "Allah is the Greatest", defaultTarget: 33),
        DhikrPreset(arabic: "لَا إِلَٰهَ إِلَّا ٱللَّٰهُ", transliteration: "La ilaha illa Allah", translation: "There is no god but Allah", defaultTarget: 100),
        DhikrPreset(arabic: "أَسْتَغْفِرُ ٱللَّٰهَ", transliteration: "Astaghfirullah", translation: "I seek forgiveness from Allah", defaultTarget: 100),
        DhikrPreset(arabic: "سُبْحَانَ ٱللَّٰهِ وَبِحَمْدِهِ", transliteration: "SubhanAllahi wa Bihamdihi", translation: "Glory be to Allah and Praise Him", defaultTarget: 100),
        DhikrPreset(arabic: "اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ", transliteration: "Salawat", translation: "O Allah, send blessings upon Muhammad", defaultTarget: 100)
    ]

    private var customPresets: [DhikrPreset] {
        guard let data = rawCustomDhikrs.data(using: .utf8),
              let items = try? JSONDecoder().decode([DhikrPreset].self, from: data) else {
            return []
        }
        return items
    }

    private var allPresets: [DhikrPreset] {
        defaultPresets + customPresets
    }

    private var safeSelectedPresetIndex: Int {
        selectedPresetIndex >= allPresets.count ? 0 : selectedPresetIndex
    }

    private var currentPreset: DhikrPreset {
        allPresets[safeSelectedPresetIndex]
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(allPresets.enumerated()), id: \.element.id) { index, preset in
                                let isSelected = safeSelectedPresetIndex == index
                                Button {
                                    triggerSelectionHaptic()
                                    selectedPresetIndex = index
                                    targetCount = preset.defaultTarget
                                    currentCount = 0
                                } label: {
                                    Text(preset.transliteration)
                                        .font(DeenType.label(.bold))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(isSelected ? DeenColor.terracotta : DeenColor.surface)
                                        .foregroundStyle(isSelected ? DeenColor.onTerracotta : DeenColor.ink)
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }

                            Button {
                                triggerSelectionHaptic()
                                showAddCustomSheet = true
                            } label: {
                                Text("Add Custom")
                                    .font(DeenType.label(.bold))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(DeenColor.surface)
                                    .foregroundStyle(DeenColor.terracotta)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    VStack(spacing: 12) {
                        if !currentPreset.arabic.isEmpty {
                            Text(currentPreset.arabic)
                                .font(DeenType.arabic(32))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(DeenColor.terracotta)
                        }

                        Text(currentPreset.transliteration)
                            .font(DeenType.heading(.bold))
                            .foregroundStyle(DeenColor.ink)

                        if !currentPreset.translation.isEmpty {
                            Text(currentPreset.translation)
                                .font(DeenType.body(.regular))
                                .foregroundStyle(DeenColor.ink)
                                .multilineTextAlignment(.center)
                        }

                        if currentPreset.isCustom {
                            Button("Remove Custom Dhikr") {
                                deleteCustomDhikr(currentPreset)
                            }
                            .font(DeenType.label(.bold))
                            .foregroundStyle(DeenColor.terracotta)
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Button {
                        incrementCounter()
                    } label: {
                        VStack(spacing: 8) {
                            Text("\(currentCount)")
                                .font(DeenType.display(.bold))
                                .foregroundStyle(DeenColor.onTerracotta)

                            Text(targetCount == 0 ? "Target: Unlimited" : "Target: \(targetCount)")
                                .font(DeenType.body(.regular))
                                .foregroundStyle(DeenColor.onTerracotta)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                        .background(DeenColor.terracotta)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    HStack(spacing: 12) {
                        Menu {
                            Button("33 Times") { setTarget(33) }
                            Button("99 Times") { setTarget(99) }
                            Button("100 Times") { setTarget(100) }
                            Button("500 Times") { setTarget(500) }
                            Button("1,000 Times") { setTarget(1000) }
                            Button("Unlimited") { setTarget(0) }
                        } label: {
                            Text(targetCount == 0 ? "Target: Unlimited" : "Target: \(targetCount)")
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.ink)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(DeenColor.surface)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }

                        Button {
                            triggerResetHaptic()
                            currentCount = 0
                        } label: {
                            Text("Reset")
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.terracotta)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(DeenColor.surface)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }

                    HStack {
                        Text("Lifetime Count")
                            .font(DeenType.body(.regular))
                            .foregroundStyle(DeenColor.ink)
                        Spacer()
                        Text("\(totalCount)")
                            .font(DeenType.heading(.bold))
                            .foregroundStyle(DeenColor.terracotta)
                    }
                    .padding(16)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(DeenColor.canvas.ignoresSafeArea())
            .navigationTitle("Tasbih")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showResetConfirmation = true
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(DeenColor.terracotta)
                    }
                    .accessibilityLabel("Reset total stats")
                }
            }
            .confirmationDialog(
                "Reset All Tasbih Counts?",
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Reset All Counters", role: .destructive) {
                    triggerResetHaptic()
                    totalCount = 0
                    currentCount = 0
                }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(isPresented: $showAddCustomSheet) {
                NavigationStack {
                    VStack(spacing: 16) {
                        TextField("Name or Transliteration", text: $newTransliteration)
                            .font(DeenType.body(.regular))
                            .padding(14)
                            .background(DeenColor.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        TextField("Arabic Text (optional)", text: $newArabic)
                            .font(DeenType.body(.regular))
                            .padding(14)
                            .background(DeenColor.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        TextField("English Translation (optional)", text: $newTranslation)
                            .font(DeenType.body(.regular))
                            .padding(14)
                            .background(DeenColor.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        HStack {
                            Text("Target Count")
                                .font(DeenType.body(.regular))
                                .foregroundStyle(DeenColor.ink)
                            Spacer()
                            Picker("Target Count", selection: $newTarget) {
                                Text("33 Times").tag(33)
                                Text("100 Times").tag(100)
                                Text("500 Times").tag(500)
                                Text("1,000 Times").tag(1000)
                                Text("Unlimited").tag(0)
                            }
                            .tint(DeenColor.terracotta)
                        }
                        .padding(14)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        Spacer()
                    }
                    .padding(16)
                    .background(DeenColor.canvas.ignoresSafeArea())
                    .navigationTitle("Add Custom Dhikr")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                showAddCustomSheet = false
                            }
                            .foregroundStyle(DeenColor.ink)
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                saveCustomDhikr()
                            }
                            .foregroundStyle(DeenColor.terracotta)
                            .disabled(newTransliteration.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }

    private func saveCustomDhikr() {
        let trimmedName = newTransliteration.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let preset = DhikrPreset(
            arabic: newArabic.trimmingCharacters(in: .whitespacesAndNewlines),
            transliteration: trimmedName,
            translation: newTranslation.trimmingCharacters(in: .whitespacesAndNewlines),
            defaultTarget: newTarget,
            isCustom: true
        )

        var list = customPresets
        list.append(preset)
        if let encoded = try? JSONEncoder().encode(list),
           let str = String(data: encoded, encoding: .utf8) {
            rawCustomDhikrs = str
        }

        selectedPresetIndex = max(0, defaultPresets.count + list.count - 1)
        targetCount = preset.defaultTarget
        currentCount = 0

        newTransliteration = ""
        newArabic = ""
        newTranslation = ""
        newTarget = 33
        showAddCustomSheet = false
        triggerCompletionHaptic()
    }

    private func deleteCustomDhikr(_ preset: DhikrPreset) {
        var list = customPresets
        list.removeAll { $0.id == preset.id }
        if let encoded = try? JSONEncoder().encode(list),
           let str = String(data: encoded, encoding: .utf8) {
            rawCustomDhikrs = str
        }
        selectedPresetIndex = 0
        targetCount = defaultPresets[0].defaultTarget
        currentCount = 0
        triggerResetHaptic()
    }

    private func incrementCounter() {
        currentCount += 1
        totalCount += 1
        if targetCount > 0 && currentCount >= targetCount {
            triggerCompletionHaptic()
            currentCount = 0
        } else {
            triggerTapHaptic()
        }
    }

    private func setTarget(_ target: Int) {
        triggerSelectionHaptic()
        targetCount = target
        currentCount = 0
    }

    private func triggerTapHaptic() {
        guard hapticFeedbackEnabled else { return }
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
    }

    private func triggerSelectionHaptic() {
        #if canImport(UIKit)
        UISelectionFeedbackGenerator().selectionChanged()
        #endif
    }

    private func triggerResetHaptic() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        #endif
    }

    private func triggerCompletionHaptic() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }
}
