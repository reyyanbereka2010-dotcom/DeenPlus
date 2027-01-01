/**
 * [INPUT]: depends on SwiftUI, CoreLocation, Combine, MapKit, LocationManager, PrayerManager, AppIconManager, DeenColor, DeenType
 * [OUTPUT]: exports SettingsView, LocationSearchView, and LocationSearchCompleterDelegate
 * [POS]: application settings tab under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
import CoreLocation
import Combine
import MapKit
#if canImport(UIKit)
import UIKit
#endif

struct SettingsView: View {
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var prayerManager: PrayerManager
    @ObservedObject private var iconManager = AppIconManager.shared

    @AppStorage("useManualLocation") private var useManualLocation: Bool = false
    @AppStorage("manualLocationName") private var manualLocationName: String = ""
    @AppStorage("appTheme") private var appTheme: String = "System"

    @State private var showLocationSearch = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    sectionHeader("Location & Prayer Calculations")

                    VStack(spacing: 8) {
                        Button {
                            triggerSelectionHaptic()
                            showLocationSearch = true
                        } label: {
                            HStack {
                                Text("Location")
                                    .font(DeenType.body(.regular))
                                    .foregroundStyle(DeenColor.ink)
                                Spacer()
                                Text(useManualLocation ? manualLocationName : (locationManager.city.isEmpty ? "Locating..." : locationManager.city))
                                    .font(DeenType.body(.bold))
                                    .foregroundStyle(DeenColor.terracotta)
                            }
                            .padding(16)
                            .background(DeenColor.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)

                        HStack {
                            Text("Automatically detect calculation settings")
                                .font(DeenType.body(.regular))
                                .foregroundStyle(DeenColor.ink)
                            Spacer()
                            Toggle("Automatically detect calculation settings", isOn: $prayerManager.autoDetectSettings)
                                .labelsHidden()
                                .tint(DeenColor.terracotta)
                        }
                        .padding(16)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        HStack {
                            Text("Calculation Method")
                                .font(DeenType.body(.regular))
                                .foregroundStyle(DeenColor.ink)
                            Spacer()
                            Picker(selection: Binding(
                                get: { prayerManager.calculationMethod },
                                set: {
                                    prayerManager.autoDetectSettings = false
                                    prayerManager.calculationMethod = $0
                                }
                            )) {
                                ForEach(PrayTimes.availableMethodKeys, id: \.key) { method in
                                    Text(method.name).tag(method.key)
                                }
                            } label: {
                                Text("Calculation Method")
                            }
                            .tint(DeenColor.terracotta)
                            .disabled(prayerManager.autoDetectSettings)
                        }
                        .padding(16)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .onChange(of: prayerManager.calculationMethod) { _, _ in
                            triggerSelectionHaptic()
                        }

                        HStack {
                            Text("Asr Calculation")
                                .font(DeenType.body(.regular))
                                .foregroundStyle(DeenColor.ink)
                            Spacer()
                            Picker(selection: Binding(
                                get: { prayerManager.juristicMethod },
                                set: {
                                    prayerManager.autoDetectSettings = false
                                    prayerManager.juristicMethod = $0
                                }
                            )) {
                                Text("Standard").tag(PrayTimes.AdjustmentMethod.Standard)
                                Text("Hanafi").tag(PrayTimes.AdjustmentMethod.Hanafi)
                                Text("Jafari").tag(PrayTimes.AdjustmentMethod.Jafari)
                            } label: {
                                Text("Asr Calculation")
                            }
                            .tint(DeenColor.terracotta)
                            .disabled(prayerManager.autoDetectSettings)
                        }
                        .padding(16)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .onChange(of: prayerManager.juristicMethod) { _, _ in
                            triggerSelectionHaptic()
                        }
                    }

                    sectionHeader("Appearance")

                    VStack(spacing: 8) {
                        NavigationLink {
                            AppIconSelectionView()
                        } label: {
                            settingsLinkRow(title: "App Icon", value: iconManager.selectedOption.displayName)
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            AppearanceSettingsView()
                        } label: {
                            settingsLinkRow(title: "Theme & Typography", value: "Terracotta")
                        }
                        .buttonStyle(.plain)

                        HStack {
                            Text("Color Scheme")
                                .font(DeenType.body(.regular))
                                .foregroundStyle(DeenColor.ink)
                            Spacer()
                            Picker("Color Scheme", selection: $appTheme) {
                                Text("System").tag("System")
                                Text("Light").tag("Light")
                                Text("Dark").tag("Dark")
                            }
                            .tint(DeenColor.terracotta)
                        }
                        .padding(16)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }

                    sectionHeader("Alerts & Audio")

                    VStack(spacing: 8) {
                        NavigationLink {
                            NotificationSettingsView()
                        } label: {
                            settingsLinkRow(title: "Prayer Alerts & Sounds", value: "Configure")
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            RecitationSettingsView()
                        } label: {
                            settingsLinkRow(title: "Reciter & Translation Audio", value: "Configure")
                        }
                        .buttonStyle(.plain)
                    }

                    sectionHeader("About")

                    VStack(spacing: 8) {
                        HStack {
                            Text("Version")
                                .font(DeenType.body(.regular))
                                .foregroundStyle(DeenColor.ink)
                            Spacer()
                            Text(appVersionLabel)
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.ink)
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
            .navigationTitle("Settings")
            .sheet(isPresented: $showLocationSearch) {
                LocationSearchView(isPresented: $showLocationSearch)
                    .environmentObject(locationManager)
                    .environmentObject(prayerManager)
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(DeenType.heading(.bold))
            .foregroundStyle(DeenColor.ink)
    }

    private func settingsLinkRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(DeenType.body(.regular))
                .foregroundStyle(DeenColor.ink)
            Spacer()
            Text(value)
                .font(DeenType.label(.bold))
                .foregroundStyle(DeenColor.terracotta)
            Image(systemName: "chevron.right")
                .font(DeenType.label(.bold))
                .foregroundStyle(DeenColor.terracotta)
        }
        .padding(16)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var appVersionLabel: String {
        let info = Bundle.main.infoDictionary
        let shortVersion = info?["CFBundleShortVersionString"] as? String ?? "1.2.0"
        let buildVersion = info?["CFBundleVersion"] as? String ?? "22"
        return "\(shortVersion) (\(buildVersion))"
    }

    private func triggerSelectionHaptic() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }
}

struct LocationSearchView: View {
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var prayerManager: PrayerManager
    @Binding var isPresented: Bool

    @State private var searchQuery = ""
    @StateObject private var completerDelegate = LocationSearchCompleterDelegate()

    @AppStorage("manualLatitude") private var manualLatitude: Double = 0.0
    @AppStorage("manualLongitude") private var manualLongitude: Double = 0.0
    @AppStorage("useManualLocation") private var useManualLocation: Bool = false
    @AppStorage("manualLocationName") private var manualLocationName: String = ""

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    Button {
                        useManualLocation = false
                        locationManager.requestLocation()
                        prayerManager.fetchPrayerTimes(latitude: locationManager.latitude, longitude: locationManager.longitude)
                        isPresented = false
                    } label: {
                        HStack {
                            Text("Use Current GPS Location")
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.ink)
                            Spacer()
                            if !useManualLocation {
                                Image(systemName: "checkmark")
                                    .font(DeenType.body(.bold))
                                    .foregroundStyle(DeenColor.terracotta)
                            }
                        }
                        .padding(16)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    ForEach(completerDelegate.results, id: \.self) { result in
                        Button {
                            selectLocation(result: result)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(result.title)
                                        .font(DeenType.body(.bold))
                                        .foregroundStyle(DeenColor.ink)
                                    if !result.subtitle.isEmpty {
                                        Text(result.subtitle)
                                            .font(DeenType.label(.regular))
                                            .foregroundStyle(DeenColor.ink)
                                    }
                                }
                                Spacer()
                            }
                            .padding(16)
                            .background(DeenColor.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(DeenColor.canvas.ignoresSafeArea())
            .searchable(text: $searchQuery, prompt: "Search city or location")
            .onChange(of: searchQuery) { _, newValue in
                completerDelegate.completer.queryFragment = newValue
            }
            .navigationTitle("Select Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        isPresented = false
                    }
                    .foregroundStyle(DeenColor.terracotta)
                }
            }
        }
    }

    private func selectLocation(result: MKLocalSearchCompletion) {
        let req = MKLocalSearch.Request(completion: result)
        let search = MKLocalSearch(request: req)
        search.start { response, _ in
            guard let item = response?.mapItems.first else { return }
            let coord = item.placemark.coordinate
            manualLatitude = coord.latitude
            manualLongitude = coord.longitude
            useManualLocation = true
            manualLocationName = result.title

            locationManager.latitude = coord.latitude
            locationManager.longitude = coord.longitude
            locationManager.city = result.title
            locationManager.shareLocation(latitude: coord.latitude, longitude: coord.longitude, city: result.title)

            prayerManager.fetchPrayerTimes(latitude: coord.latitude, longitude: coord.longitude)
            isPresented = false
        }
    }
}

class LocationSearchCompleterDelegate: NSObject, ObservableObject, MKLocalSearchCompleterDelegate {
    @Published var results: [MKLocalSearchCompletion] = []
    let completer = MKLocalSearchCompleter()

    override init() {
        super.init()
        completer.delegate = self
        completer.resultTypes = [.address, .pointOfInterest]
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        DispatchQueue.main.async {
            self.results = completer.results
        }
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        #if DEBUG
        print("Location completer error:", error)
        #endif
    }
}
