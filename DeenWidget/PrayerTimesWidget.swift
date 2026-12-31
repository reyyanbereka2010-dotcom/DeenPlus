//
//  PrayerTimesWidget.swift
//  DeenWidget
//
//  Created by Reyyan Bereka on 9/19/26.
//

import WidgetKit
import SwiftUI

struct PrayerEntry: TimelineEntry {
    let date: Date
    let nextPrayerName: String
    let nextPrayerDate: Date
    let formattedTime: String
    let iconName: String
    let locationName: String
    let dailyPrayers: [(name: String, time: String, isNext: Bool)]
}

struct PrayerTimesTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PrayerEntry {
        PrayerEntry(
            date: Date(),
            nextPrayerName: "Dhuhr",
            nextPrayerDate: Date().addingTimeInterval(3600),
            formattedTime: "1:15 PM",
            iconName: "sun.max.fill",
            locationName: "Local Time",
            dailyPrayers: [
                ("Fajr", "5:30 AM", false),
                ("Dhuhr", "1:15 PM", true),
                ("Asr", "4:45 PM", false),
                ("Maghrib", "7:20 PM", false),
                ("Isha", "8:45 PM", false)
            ]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let now = Date()

        let userDefaults = UserDefaults(suiteName: "group.com.reyber.Deen") ?? UserDefaults.standard
        let hasLocation = userDefaults.object(forKey: "cached_location_lat") != nil &&
            userDefaults.object(forKey: "cached_location_lon") != nil
        let activeLat = hasLocation ? userDefaults.double(forKey: "cached_location_lat") : 21.4225
        let activeLng = hasLocation ? userDefaults.double(forKey: "cached_location_lon") : 39.8262
        let city = hasLocation ? (userDefaults.string(forKey: "cached_location_city") ?? "Local Time") : "Makkah"

        let settings = userDefaults.dictionary(forKey: "prayer_widget_settings") as? [String: String] ?? [:]
        let method = settings["method"] ?? "ISNA"
        let juristic = settings["juristic"].flatMap(PrayTimes.AdjustmentMethod.init(rawValue:)) ?? .Standard
        let highLats = settings["highLats"].flatMap(PrayTimes.ElavationMethod.init(rawValue:)) ?? .NightMiddle
        let entry = makeEntry(for: now, activeLat: activeLat, activeLng: activeLng, city: city,
                              method: method, juristic: juristic, highLats: highLats)

        // Schedule next refresh right after the next prayer starts, or at most in 15 minutes
        let nextUpdate = entry.nextPrayerDate > now
            ? min(entry.nextPrayerDate.addingTimeInterval(10), now.addingTimeInterval(900))
            : now.addingTimeInterval(900)

        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func makeEntry(for date: Date, activeLat: Double, activeLng: Double, city: String,
                           method: String, juristic: PrayTimes.AdjustmentMethod,
                           highLats: PrayTimes.ElavationMethod) -> PrayerEntry {
        let pt = PrayTimes(method: method, juristic: juristic, highLats: highLats)
        let times = pt.calculate(for: [activeLat, activeLng], date: date)

        let rawPrayers: [(name: String, timeStr: String, icon: String)] = [
            ("Fajr", times.fajr, "sunrise.fill"),
            ("Dhuhr", times.dhuhr, "sun.max.fill"),
            ("Asr", times.asr, "sun.max"),
            ("Maghrib", times.maghrib, "sunset.fill"),
            ("Isha", times.isha, "moon.stars.fill")
        ]

        struct ParsedPrayer {
            let name: String
            let date: Date
            let time12H: String
            let icon: String
        }

        var parsedPrayers: [ParsedPrayer] = []
        for p in rawPrayers {
            if let pDate = parsePrayerDate(from: p.timeStr, baseDate: date) {
                let time12H = formatTo12Hour(date: pDate)
                parsedPrayers.append(ParsedPrayer(name: p.name, date: pDate, time12H: time12H, icon: p.icon))
            }
        }

        var nextItem: ParsedPrayer? = nil

        // Find the first prayer today whose parsed date is strictly in the future
        for p in parsedPrayers {
            if p.date > date {
                nextItem = p
                break
            }
        }

        // If all prayers today have passed, calculate tomorrow's Fajr
        if nextItem == nil {
            if let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: date) {
                let tomorrowTimes = pt.calculate(for: [activeLat, activeLng], date: tomorrow)
                if let tomorrowFajrDate = parsePrayerDate(from: tomorrowTimes.fajr, baseDate: tomorrow) {
                    let time12H = formatTo12Hour(date: tomorrowFajrDate)
                    nextItem = ParsedPrayer(name: "Fajr", date: tomorrowFajrDate, time12H: time12H, icon: "sunrise.fill")
                }
            }
        }

        let fallbackTime = parsedPrayers.first?.time12H ?? "5:30 AM"
        let finalNext = nextItem ?? ParsedPrayer(
            name: "Fajr",
            date: date.addingTimeInterval(3600),
            time12H: fallbackTime,
            icon: "sunrise.fill"
        )

        let dailyList = parsedPrayers.map { p in
            (name: p.name, time: p.time12H, isNext: p.name == finalNext.name)
        }

        return PrayerEntry(
            date: date,
            nextPrayerName: finalNext.name,
            nextPrayerDate: finalNext.date,
            formattedTime: finalNext.time12H,
            iconName: finalNext.icon,
            locationName: city,
            dailyPrayers: dailyList
        )
    }

    private func parsePrayerDate(from timeStr: String, baseDate: Date) -> Date? {
        let trimmed = timeStr.trimmingCharacters(in: .whitespacesAndNewlines)
        let isPM = trimmed.lowercased().contains("pm")
        let isAM = trimmed.lowercased().contains("am")

        let clean = trimmed.replacingOccurrences(of: "AM", with: "", options: .caseInsensitive)
                           .replacingOccurrences(of: "PM", with: "", options: .caseInsensitive)
                           .trimmingCharacters(in: .whitespacesAndNewlines)

        let components = clean.components(separatedBy: ":")
        guard components.count >= 2,
              var hour = Int(components[0].trimmingCharacters(in: .whitespaces)),
              let minute = Int(components[1].trimmingCharacters(in: .whitespaces)) else {
            return nil
        }

        if isPM && hour < 12 {
            hour += 12
        } else if isAM && hour == 12 {
            hour = 0
        }

        let cal = Calendar.current
        var comp = cal.dateComponents([.year, .month, .day], from: baseDate)
        comp.hour = hour
        comp.minute = minute
        comp.second = 0
        return cal.date(from: comp)
    }

    private func formatTo12Hour(date: Date) -> String {
        let outFormatter = DateFormatter()
        outFormatter.locale = Locale(identifier: "en_US_POSIX")
        outFormatter.dateFormat = "h:mm a"
        return outFormatter.string(from: date)
    }
}

struct PrayerTimesWidgetEntryView: View {
    var entry: PrayerEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        default:
            largeView
        }
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: entry.iconName)
                    .font(DeenType.body(.bold))
                    .foregroundStyle(DeenColor.terracotta)
                Spacer()
                Text(entry.formattedTime)
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.ink)
            }

            Spacer()

            Text(entry.nextPrayerName)
                .font(DeenType.heading(.bold))
                .foregroundStyle(DeenColor.ink)

            Text(entry.nextPrayerDate, style: .timer)
                .font(DeenType.body(.bold))
                .foregroundStyle(DeenColor.terracotta)
        }
        .padding(14)
        .containerBackground(DeenColor.canvas, for: .widget)
    }

    private var mediumView: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: entry.iconName)
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                    Text(entry.nextPrayerName)
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(DeenColor.ink)
                }

                Text(entry.locationName)
                    .font(DeenType.label(.regular))
                    .foregroundStyle(DeenColor.ink)
                    .lineLimit(1)

                Spacer()

                Text(entry.nextPrayerDate, style: .timer)
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.terracotta)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 4) {
                ForEach(entry.dailyPrayers, id: \.name) { p in
                    HStack {
                        Text(p.name)
                            .font(DeenType.label(p.isNext ? .bold : .regular))
                            .foregroundStyle(p.isNext ? DeenColor.onTerracotta : DeenColor.ink)
                        Spacer()
                        Text(p.time)
                            .font(DeenType.label(p.isNext ? .bold : .regular))
                            .foregroundStyle(p.isNext ? DeenColor.onTerracotta : DeenColor.ink)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(p.isNext ? DeenColor.terracotta : DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(14)
        .containerBackground(DeenColor.canvas, for: .widget)
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Prayer Schedule")
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(DeenColor.ink)
                    Text(entry.locationName)
                        .font(DeenType.label(.regular))
                        .foregroundStyle(DeenColor.ink)
                }
                Spacer()
                Image(systemName: entry.iconName)
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.terracotta)
            }

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.nextPrayerName)
                        .font(DeenType.body(.bold))
                        .foregroundStyle(DeenColor.onTerracotta)
                    Text(entry.formattedTime)
                        .font(DeenType.label(.regular))
                        .foregroundStyle(DeenColor.onTerracotta)
                }
                Spacer()
                Text(entry.nextPrayerDate, style: .timer)
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.onTerracotta)
            }
            .padding(12)
            .background(DeenColor.terracotta)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(spacing: 6) {
                ForEach(entry.dailyPrayers, id: \.name) { p in
                    HStack {
                        Text(p.name)
                            .font(DeenType.body(p.isNext ? .bold : .regular))
                            .foregroundStyle(p.isNext ? DeenColor.terracotta : DeenColor.ink)
                        Spacer()
                        Text(p.time)
                            .font(DeenType.body(p.isNext ? .bold : .regular))
                            .foregroundStyle(p.isNext ? DeenColor.terracotta : DeenColor.ink)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
        .padding(14)
        .containerBackground(DeenColor.canvas, for: .widget)
    }
}

struct PrayerTimesWidget: Widget {
    let kind: String = "PrayerTimesWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PrayerTimesTimelineProvider()) { entry in
            PrayerTimesWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Prayer Times")
        .description("Track upcoming prayer times and real-time countdown.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
