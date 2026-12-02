/**
 * [INPUT]: depends on SwiftUI, QiblaManager, LocationManager, QiblaSettings, QiblaCompassDiscView, DeenColor, DeenType
 * [OUTPUT]: exports QiblaView and SimpleDirectionBanner
 * [POS]: Qibla finder tab under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct QiblaView: View {
    @EnvironmentObject var qiblaManager: QiblaManager
    @EnvironmentObject var locationManager: LocationManager

    @AppStorage("qiblaConfigMode") private var configMode: String = QiblaConfigurationMode.automatic.rawValue
    @AppStorage("qiblaCompassStyle") private var compassStyle: String = QiblaCompassDialStyle.modern.rawValue
    @AppStorage("qiblaNeedleStyle") private var needleStyle: String = QiblaNeedleStyle.kaaba.rawValue
    @AppStorage("qiblaDistanceUnit") private var distanceUnit: String = QiblaAutoSettings.autoDistanceUnit().rawValue
    @AppStorage("qiblaShowLevelBubble") private var showLevelBubble: Bool = false
    @AppStorage("qiblaAlignmentTolerance") private var alignmentTolerance: Double = 4.0
    @AppStorage("qiblaHapticEnabled") private var hapticEnabled: Bool = true
    @AppStorage("qiblaHapticIntensity") private var hapticIntensity: String = QiblaHapticIntensity.crisp.rawValue

    @State private var qiblaViewActive = false
    @State private var hasVibrated = false
    @State private var showCustomizationSheet = false
    @State private var isRecalculating = false

    private var activeDialStyle: QiblaCompassDialStyle {
        QiblaCompassDialStyle(rawValue: compassStyle) ?? .modern
    }

    private var activeNeedleStyle: QiblaNeedleStyle {
        QiblaNeedleStyle(rawValue: needleStyle) ?? .kaaba
    }

    private var activeDistanceUnit: QiblaDistanceUnit {
        if configMode == QiblaConfigurationMode.automatic.rawValue {
            return QiblaAutoSettings.autoDistanceUnit()
        }
        return QiblaDistanceUnit(rawValue: distanceUnit) ?? .kilometers
    }

    private var isAligned: Bool {
        qiblaManager.isFacingQibla(tolerance: alignmentTolerance)
    }

    private func playAlignmentHaptic() {
        guard hapticEnabled else { return }
        #if canImport(UIKit)
        let intensity = QiblaHapticIntensity(rawValue: hapticIntensity) ?? .crisp
        switch intensity {
        case .subtle:
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        case .crisp:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .strong:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
        #endif
    }

    private func recalculateLocationAndQibla() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif

        isRecalculating = true
        locationManager.recalculateLocation()

        let lat = locationManager.latitude != 0 ? locationManager.latitude : QiblaManager.kaabaLatitude
        let lon = locationManager.longitude != 0 ? locationManager.longitude : QiblaManager.kaabaLongitude
        qiblaManager.recalculateQibla(latitude: lat, longitude: lon)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            isRecalculating = false
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    SimpleDirectionBanner(
                        isAligned: isAligned,
                        offset: qiblaManager.relativeOffsetToQibla,
                        accentColor: DeenColor.terracotta
                    )

                    VStack(spacing: 12) {
                        QiblaCompassDiscView(
                            qiblaManager: qiblaManager,
                            dialStyle: activeDialStyle,
                            needleStyle: activeNeedleStyle,
                            showLevel: showLevelBubble,
                            accentColor: DeenColor.terracotta
                        )

                        Text("\(Int(qiblaManager.heading.rounded()))° \(qiblaManager.headingCardinalShort)")
                            .font(DeenType.display(.bold))
                            .foregroundStyle(DeenColor.ink)
                    }

                    VStack(spacing: 10) {
                        infoRow(
                            title: "Distance to Kaaba",
                            value: qiblaManager.formattedDistanceToKaaba(
                                userLat: locationManager.latitude != 0 ? locationManager.latitude : QiblaManager.kaabaLatitude,
                                userLon: locationManager.longitude != 0 ? locationManager.longitude : QiblaManager.kaabaLongitude,
                                unit: activeDistanceUnit
                            )
                        )

                        infoRow(
                            title: "Qibla Bearing",
                            value: String(format: "%.0f° %@", qiblaManager.qiblaDirection, qiblaManager.qiblaCardinalShort)
                        )

                        infoRow(
                            title: "Location",
                            value: locationManager.city == "Unknown" ? "Locating..." : locationManager.city
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(DeenColor.canvas.ignoresSafeArea())
            .navigationTitle("Qibla")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showCustomizationSheet = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundStyle(DeenColor.terracotta)
                    }
                    .accessibilityLabel("Compass Settings")

                    Button {
                        recalculateLocationAndQibla()
                    } label: {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .foregroundStyle(DeenColor.terracotta)
                    }
                    .disabled(isRecalculating)
                    .accessibilityLabel("Recalibrate compass")
                }
            }
            .sheet(isPresented: $showCustomizationSheet) {
                QiblaCustomizationSheet()
            }
            .onAppear {
                qiblaViewActive = true
                qiblaManager.startUpdatingHeading()
                locationManager.requestLocation()
                let lat = locationManager.latitude != 0 ? locationManager.latitude : QiblaManager.kaabaLatitude
                let lon = locationManager.longitude != 0 ? locationManager.longitude : QiblaManager.kaabaLongitude
                qiblaManager.recalculateQibla(latitude: lat, longitude: lon)
            }
            .onDisappear {
                qiblaViewActive = false
                hasVibrated = false
                qiblaManager.stopUpdatingHeading()
            }
            .onChange(of: locationManager.latitude) { _, newLat in
                if newLat != 0 {
                    qiblaManager.calculateQibla(latitude: newLat, longitude: locationManager.longitude)
                }
            }
            .onChange(of: locationManager.longitude) { _, newLon in
                if newLon != 0 {
                    qiblaManager.calculateQibla(latitude: locationManager.latitude, longitude: newLon)
                }
            }
            .onChange(of: isAligned) { _, aligned in
                if aligned && !hasVibrated && qiblaViewActive {
                    hasVibrated = true
                    playAlignmentHaptic()
                } else if !aligned {
                    hasVibrated = false
                }
            }
        }
    }

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(DeenType.body(.regular))
                .foregroundStyle(DeenColor.ink)
            Spacer()
            Text(value)
                .font(DeenType.body(.bold))
                .foregroundStyle(DeenColor.ink)
        }
        .padding(16)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct SimpleDirectionBanner: View {
    let isAligned: Bool
    let offset: Double
    let accentColor: Color

    private var degreesToTurn: Int {
        Int(abs(offset).rounded())
    }

    private var isTurnRight: Bool {
        offset > 0
    }

    var body: some View {
        HStack(spacing: 12) {
            if isAligned {
                Image(systemName: "checkmark.circle.fill")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.onTerracotta)

                Text("Facing the Kaaba")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.onTerracotta)
            } else {
                Image(systemName: isTurnRight ? "arrow.turn.up.right" : "arrow.turn.up.left")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.terracotta)

                Text(isTurnRight ? "Turn \(degreesToTurn)° Right" : "Turn \(degreesToTurn)° Left")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(isAligned ? DeenColor.terracotta : DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
