/**
 * [INPUT]: depends on SwiftUI, QiblaSettings, QiblaAutoSettings, DeenColor, DeenType
 * [OUTPUT]: exports QiblaCustomizationSheet
 * [POS]: Qibla calibration and preferences sheet under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct QiblaCustomizationSheet: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage("qiblaConfigMode") private var configMode: String = QiblaConfigurationMode.automatic.rawValue
    @AppStorage("qiblaDistanceUnit") private var distanceUnit: String = QiblaAutoSettings.autoDistanceUnit().rawValue
    @AppStorage("qiblaNorthReference") private var northReference: String = QiblaNorthReference.trueNorth.rawValue
    @AppStorage("qiblaHapticEnabled") private var hapticEnabled: Bool = true
    @AppStorage("qiblaHapticIntensity") private var hapticIntensity: String = QiblaHapticIntensity.crisp.rawValue
    @AppStorage("qiblaAlignmentTolerance") private var alignmentTolerance: Double = 4.0

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Compass Mode")
                            .font(DeenType.heading(.bold))
                            .foregroundStyle(DeenColor.ink)

                        Picker("Configuration Mode", selection: $configMode) {
                            Text("Automatic").tag(QiblaConfigurationMode.automatic.rawValue)
                            Text("Custom").tag(QiblaConfigurationMode.custom.rawValue)
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: configMode) { _, newMode in
                            if newMode == QiblaConfigurationMode.automatic.rawValue {
                                QiblaAutoSettings.applyRecommended()
                            }
                        }
                    }
                    .padding(16)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Alignment Feedback")
                            .font(DeenType.heading(.bold))
                            .foregroundStyle(DeenColor.ink)

                        Toggle("Vibrate on Kaaba Alignment", isOn: $hapticEnabled)
                            .font(DeenType.body(.regular))
                            .tint(DeenColor.terracotta)

                        if hapticEnabled {
                            HStack {
                                Text("Vibration Strength")
                                    .font(DeenType.body(.regular))
                                    .foregroundStyle(DeenColor.ink)
                                Spacer()
                                Picker("Vibration Strength", selection: $hapticIntensity) {
                                    ForEach(QiblaHapticIntensity.allCases) { item in
                                        Text(item.displayName).tag(item.rawValue)
                                    }
                                }
                                .tint(DeenColor.terracotta)
                            }
                        }
                    }
                    .padding(16)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    if configMode == QiblaConfigurationMode.custom.rawValue {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Units & Sensitivity")
                                .font(DeenType.heading(.bold))
                                .foregroundStyle(DeenColor.ink)

                            HStack {
                                Text("North Reference")
                                    .font(DeenType.body(.regular))
                                    .foregroundStyle(DeenColor.ink)
                                Spacer()
                                Picker("North Reference", selection: $northReference) {
                                    ForEach(QiblaNorthReference.allCases) { ref in
                                        Text(ref.displayName).tag(ref.rawValue)
                                    }
                                }
                                .tint(DeenColor.terracotta)
                            }

                            HStack {
                                Text("Distance Unit")
                                    .font(DeenType.body(.regular))
                                    .foregroundStyle(DeenColor.ink)
                                Spacer()
                                Picker("Distance Unit", selection: $distanceUnit) {
                                    ForEach(QiblaDistanceUnit.allCases) { unit in
                                        Text(unit.displayName).tag(unit.rawValue)
                                    }
                                }
                                .tint(DeenColor.terracotta)
                            }

                            HStack {
                                Text("Alignment Tolerance")
                                    .font(DeenType.body(.regular))
                                    .foregroundStyle(DeenColor.ink)
                                Spacer()
                                Picker("Alignment Tolerance", selection: $alignmentTolerance) {
                                    Text("Precise (2°)").tag(2.0)
                                    Text("Standard (4°)").tag(4.0)
                                    Text("Relaxed (6°)").tag(6.0)
                                }
                                .tint(DeenColor.terracotta)
                            }
                        }
                        .padding(16)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(DeenColor.canvas.ignoresSafeArea())
            .navigationTitle("Compass Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(DeenType.body(.bold))
                    .foregroundStyle(DeenColor.terracotta)
                }
            }
        }
    }
}
