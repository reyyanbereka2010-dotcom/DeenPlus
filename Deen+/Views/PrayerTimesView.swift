/**
 * [INPUT]: depends on SwiftUI, Combine, PrayerManager, HijriCalendarManager, DeenColor, DeenType
 * [OUTPUT]: exports PrayerTimesView, PrayerRow, and NightTimingRow
 * [POS]: daily prayer schedule tab under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
import Combine
#if canImport(UIKit)
import UIKit
#endif

struct PrayerTimesView: View {

    @EnvironmentObject var prayerManager: PrayerManager
    @State private var currentTime = Date()

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let hijriManager = HijriCalendarManager.shared

    static let prayerFormatter24: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "HH:mm"
        return f
    }()

    static let prayerFormatterSingleHour: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "H:mm"
        return f
    }()

    static let prayerDisplayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "h:mm a"
        return f
    }()

    private struct PrayerItem {
        let name: String
        let time: String
        let icon: String
        let isSalah: Bool
        let isNext: Bool
        let isCurrent: Bool
        let timeRemaining: String?
    }

    private var calculatedPrayers: [PrayerItem] {
        let rawPrayers: [(name: String, time: String, icon: String, isSalah: Bool)] = [
            ("Fajr", prayerManager.prayerTimes.fajr, "sunrise.fill", true),
            ("Sunrise", prayerManager.prayerTimes.sunrise, "sun.min.fill", false),
            ("Dhuhr", prayerManager.prayerTimes.dhuhr, "sun.max.fill", true),
            ("Asr", prayerManager.prayerTimes.asr, "sun.max", true),
            ("Maghrib", prayerManager.prayerTimes.maghrib, "sunset.fill", true),
            ("Isha", prayerManager.prayerTimes.isha, "moon.stars.fill", true)
        ]

        let salahOnly = rawPrayers.filter { $0.isSalah }

        var currentSalahName: String? = nil
        for p in salahOnly {
            if let prayerDate = parsePrayerDate(from: p.time, baseDate: currentTime) {
                let elapsed = currentTime.timeIntervalSince(prayerDate)
                if elapsed >= 0 && elapsed <= 1200 {
                    currentSalahName = p.name
                    break
                }
            }
        }

        var nextSalahName: String? = nil
        var nextSalahDiff: Int? = nil
        for p in salahOnly {
            if let prayerDate = parsePrayerDate(from: p.time, baseDate: currentTime), prayerDate > currentTime {
                nextSalahName = p.name
                nextSalahDiff = Int(prayerDate.timeIntervalSince(currentTime))
                break
            }
        }

        if nextSalahName == nil, let fajr = salahOnly.first {
            if let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: currentTime),
               let tomorrowFajr = parsePrayerDate(from: fajr.time, baseDate: tomorrow) {
                nextSalahName = fajr.name
                nextSalahDiff = max(0, Int(tomorrowFajr.timeIntervalSince(currentTime)))
            }
        }

        return rawPrayers.map { p in
            let isNext = (p.name == nextSalahName)
            let isCurrent = (p.name == currentSalahName)
            let remaining: String? = isNext ? formatRemaining(nextSalahDiff ?? 0) : nil

            return PrayerItem(
                name: p.name,
                time: p.time,
                icon: p.icon,
                isSalah: p.isSalah,
                isNext: isNext,
                isCurrent: isCurrent,
                timeRemaining: remaining
            )
        }
    }

    private func formatRemaining(_ diff: Int) -> String {
        let hours = diff / 3600
        let mins = (diff % 3600) / 60
        let secs = diff % 60
        if hours > 0 {
            return "in \(hours)h \(mins)m"
        } else if mins > 0 {
            return "in \(mins)m \(secs)s"
        } else {
            return "in \(secs)s"
        }
    }

    private func parsePrayerDate(from timeString: String, baseDate: Date) -> Date? {
        let cleanTime = timeString.components(separatedBy: " ").first ?? timeString
        guard let parsedDate = Self.prayerFormatter24.date(from: cleanTime) ?? Self.prayerFormatterSingleHour.date(from: cleanTime) else {
            return nil
        }

        let cal = Calendar.current
        var components = cal.dateComponents([.hour, .minute], from: parsedDate)
        components.year = cal.component(.year, from: baseDate)
        components.month = cal.component(.month, from: baseDate)
        components.day = cal.component(.day, from: baseDate)
        components.second = 0
        return cal.date(from: components)
    }

    var body: some View {
        let hijri = hijriManager.getHijriDate()

        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(hijri.formattedEn)
                            .font(DeenType.heading(.bold))
                            .foregroundStyle(DeenColor.ink)

                        Text(hijri.formattedAr)
                            .font(DeenType.arabic(20))
                            .foregroundStyle(DeenColor.terracotta)

                        if let event = hijri.event {
                            Text("Today: \(event.title)")
                                .font(DeenType.label(.bold))
                                .foregroundStyle(DeenColor.terracotta)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    VStack(spacing: 8) {
                        NavigationLink {
                            MonthlyCalendarView()
                        } label: {
                            HStack {
                                Label("Monthly Prayer Schedule", systemImage: "calendar")
                                    .font(DeenType.body(.bold))
                                    .foregroundStyle(DeenColor.ink)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(DeenType.label(.bold))
                                    .foregroundStyle(DeenColor.terracotta)
                            }
                            .padding(16)
                            .background(DeenColor.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            IslamicEventsView()
                        } label: {
                            HStack {
                                Label("Islamic Calendar", systemImage: "star.fill")
                                    .font(DeenType.body(.bold))
                                    .foregroundStyle(DeenColor.ink)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(DeenType.label(.bold))
                                    .foregroundStyle(DeenColor.terracotta)
                            }
                            .padding(16)
                            .background(DeenColor.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Today's Timings")
                            .font(DeenType.heading(.bold))
                            .foregroundStyle(DeenColor.ink)

                        if prayerManager.isLoading {
                            ProgressView("Calculating prayer times...")
                                .frame(maxWidth: .infinity)
                                .padding(20)
                        } else {
                            ForEach(calculatedPrayers, id: \.name) { prayer in
                                PrayerRow(
                                    name: prayer.name,
                                    time: prayer.time,
                                    icon: prayer.icon,
                                    isNext: prayer.isNext,
                                    isCurrent: prayer.isCurrent,
                                    timeRemaining: prayer.timeRemaining
                                )
                            }
                        }
                    }

                    if let night = prayerManager.prayerTimes.calculateNightTimings(for: currentTime) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Night Timings")
                                .font(DeenType.heading(.bold))
                                .foregroundStyle(DeenColor.ink)

                            NightTimingRow(
                                title: "Tahajjud (Last Third)",
                                time: night.formattedTahajjud,
                                icon: "moon.stars.fill",
                                isActive: night.isTahajjudActiveNow
                            )

                            NightTimingRow(
                                title: "Islamic Midnight",
                                time: night.formattedMidnight,
                                icon: "clock.arrow.circlepath",
                                isActive: false
                            )
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(DeenColor.canvas.ignoresSafeArea())
            .navigationTitle("Prayer Times")
            .onReceive(timer) { newTime in
                currentTime = newTime
            }
        }
    }
}

struct PrayerRow: View {

    let name: String
    let time: String
    let icon: String
    var isNext: Bool = false
    var isCurrent: Bool = false
    var timeRemaining: String? = nil

    var body: some View {
        let highlighted = isNext || isCurrent
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(DeenType.body(.bold))
                .foregroundStyle(highlighted ? DeenColor.terracotta : DeenColor.ink)
                .frame(width: 24)

            Text(name)
                .font(DeenType.body(highlighted ? .bold : .regular))
                .foregroundStyle(highlighted ? DeenColor.terracotta : DeenColor.ink)

            if isNext, let remaining = timeRemaining {
                Text(remaining)
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)
            } else if isCurrent {
                Text("Now")
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)
            }

            Spacer()

            Text(convertTime(time))
                .font(DeenType.body(highlighted ? .bold : .regular))
                .foregroundStyle(highlighted ? DeenColor.terracotta : DeenColor.ink)
        }
        .padding(16)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture {
            #if canImport(UIKit)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            #endif
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(name), \(convertTime(time))\(isNext ? ", Next prayer, \(timeRemaining ?? "")" : "")\(isCurrent ? ", Active now" : "")")
    }

    func convertTime(_ time: String) -> String {
        let cleanTime = time.components(separatedBy: " ").first ?? time
        if let date = PrayerTimesView.prayerFormatter24.date(from: cleanTime) ?? PrayerTimesView.prayerFormatterSingleHour.date(from: cleanTime) {
            return PrayerTimesView.prayerDisplayFormatter.string(from: date)
        }
        return time
    }
}

struct NightTimingRow: View {
    let title: String
    let time: String
    let icon: String
    let isActive: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(DeenType.body(.bold))
                .foregroundStyle(isActive ? DeenColor.terracotta : DeenColor.ink)
                .frame(width: 24)

            Text(title)
                .font(DeenType.body(isActive ? .bold : .regular))
                .foregroundStyle(isActive ? DeenColor.terracotta : DeenColor.ink)

            Spacer()

            Text(time)
                .font(DeenType.body(isActive ? .bold : .regular))
                .foregroundStyle(isActive ? DeenColor.terracotta : DeenColor.ink)
        }
        .padding(16)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
