/**
 * [INPUT]: depends on SwiftUI, Combine, PrayerManager, LocationManager, HijriCalendarManager, RecentlyReadManager, DeenColor, DeenType
 * [OUTPUT]: exports HomeView, PrayerStatus, DailyPrayerItem, and DailyAyah
 * [POS]: primary dashboard tab under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
import Combine
#if canImport(UIKit)
import UIKit
#endif

enum PrayerStatus {
    case isNow(name: String, time: String, minutesAgo: Int)
    case upcoming(name: String, time: String, timeRemaining: String)

    var prayerName: String {
        switch self {
        case .isNow(let name, _, _): return name
        case .upcoming(let name, _, _): return name
        }
    }
}

struct DailyPrayerItem: Identifiable {
    let id = UUID()
    let name: String
    let rawTime: String
    let formattedTime: String
    let icon: String
    let isPassed: Bool
    let isCurrent: Bool
    let isNext: Bool
}

struct DailyAyah {
    let arabic: String
    let translation: String
    let surah: String
    let surahNumber: Int
    let ayahNumber: Int
}

struct HomeView: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var prayerManager: PrayerManager
    @EnvironmentObject var locationManager: LocationManager

    @AppStorage("tasbih_total_count") private var totalTasbihCount: Int = 0

    @State private var currentTime = Date()
    @State private var recentlyRead: RecentlyRead? = nil
    @State private var showCopiedBanner = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let hijriManager = HijriCalendarManager.shared

    private static let prayerFormatter24: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "HH:mm"
        return f
    }()

    private static let prayerFormatterSingleHour: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "H:mm"
        return f
    }()

    private static let prayerDisplayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "h:mm a"
        return f
    }()

    private let dailyVerses: [DailyAyah] = [
        DailyAyah(
            arabic: "فَإِنَّ مَعَ الْعُسْرِ يُسْرًا • إِنَّ مَعَ الْعُسْرِ يُسْرًا",
            translation: "For indeed, with hardship will be ease. Indeed, with hardship will be ease.",
            surah: "Ash-Sharh",
            surahNumber: 94,
            ayahNumber: 5
        ),
        DailyAyah(
            arabic: "وَقَالَ رَبُّكُمُ ادْعُونِي أَسْتَجِبْ لَكُمْ",
            translation: "And your Lord says, \"Call upon Me; I will respond to you.\"",
            surah: "Ghafir",
            surahNumber: 40,
            ayahNumber: 60
        ),
        DailyAyah(
            arabic: "أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ",
            translation: "Unquestionably, by the remembrance of Allah hearts are assured.",
            surah: "Ar-Ra'd",
            surahNumber: 13,
            ayahNumber: 28
        ),
        DailyAyah(
            arabic: "وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ",
            translation: "And whoever relies upon Allah, then He is sufficient for him.",
            surah: "At-Talaq",
            surahNumber: 65,
            ayahNumber: 3
        ),
        DailyAyah(
            arabic: "وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ",
            translation: "And He is with you wherever you are.",
            surah: "Al-Hadid",
            surahNumber: 57,
            ayahNumber: 4
        ),
        DailyAyah(
            arabic: "إِنَّ اللَّهَ مَعَ الصَّابِرِينَ",
            translation: "Indeed, Allah is with the patient.",
            surah: "Al-Baqarah",
            surahNumber: 2,
            ayahNumber: 153
        ),
        DailyAyah(
            arabic: "وَرَحْمَتِي وَسِعَتْ كُلَّ شَيْءٍ",
            translation: "My mercy encompasses all things.",
            surah: "Al-A'raf",
            surahNumber: 7,
            ayahNumber: 156
        ),
        DailyAyah(
            arabic: "رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ",
            translation: "Our Lord, give us in this world that which is good and in the Hereafter that which is good and protect us from the punishment of the Fire.",
            surah: "Al-Baqarah",
            surahNumber: 2,
            ayahNumber: 201
        )
    ]

    private var todayAyah: DailyAyah {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: currentTime) ?? 1
        return dailyVerses[dayOfYear % dailyVerses.count]
    }

    private var prayerList: [(name: String, time: String, icon: String)] {
        [
            ("Fajr", prayerManager.prayerTimes.fajr, "sunrise.fill"),
            ("Sunrise", prayerManager.prayerTimes.sunrise, "sun.and.horizon.fill"),
            ("Dhuhr", prayerManager.prayerTimes.dhuhr, "sun.max.fill"),
            ("Asr", prayerManager.prayerTimes.asr, "sun.haze.fill"),
            ("Maghrib", prayerManager.prayerTimes.maghrib, "sunset.fill"),
            ("Isha", prayerManager.prayerTimes.isha, "moon.stars.fill")
        ]
    }

    private func parsePrayerDate(from timeStr: String, baseDate: Date) -> Date? {
        let cleanTime = timeStr.components(separatedBy: " ").first ?? timeStr
        guard let parsed = Self.prayerFormatter24.date(from: cleanTime) ?? Self.prayerFormatterSingleHour.date(from: cleanTime) else {
            return nil
        }
        let cal = Calendar.current
        var components = cal.dateComponents([.hour, .minute], from: parsed)
        components.year = cal.component(.year, from: baseDate)
        components.month = cal.component(.month, from: baseDate)
        components.day = cal.component(.day, from: baseDate)
        return cal.date(from: components)
    }

    var currentPrayerStatus: PrayerStatus {
        let mainPrayers = [
            ("Fajr", prayerManager.prayerTimes.fajr),
            ("Dhuhr", prayerManager.prayerTimes.dhuhr),
            ("Asr", prayerManager.prayerTimes.asr),
            ("Maghrib", prayerManager.prayerTimes.maghrib),
            ("Isha", prayerManager.prayerTimes.isha)
        ]

        for prayer in mainPrayers {
            if let prayerDate = parsePrayerDate(from: prayer.1, baseDate: currentTime) {
                let elapsed = currentTime.timeIntervalSince(prayerDate)
                if elapsed >= 0 && elapsed <= 1200 {
                    return .isNow(name: prayer.0, time: formatTimeString(prayer.1), minutesAgo: Int(elapsed / 60))
                }
            }
        }

        for prayer in mainPrayers {
            if let prayerDate = parsePrayerDate(from: prayer.1, baseDate: currentTime), prayerDate > currentTime {
                let diff = Int(prayerDate.timeIntervalSince(currentTime))
                let hours = diff / 3600
                let mins = (diff % 3600) / 60
                let secs = diff % 60
                let remaining = hours > 0 ? "in \(hours)h \(mins)m" : (mins > 0 ? "in \(mins)m \(secs)s" : "in \(secs)s")
                return .upcoming(name: prayer.0, time: formatTimeString(prayer.1), timeRemaining: remaining)
            }
        }

        if let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: currentTime),
           let tomorrowFajr = parsePrayerDate(from: mainPrayers[0].1, baseDate: tomorrow) {
            let diff = max(0, Int(tomorrowFajr.timeIntervalSince(currentTime)))
            return .upcoming(name: mainPrayers[0].0, time: formatTimeString(mainPrayers[0].1), timeRemaining: "in \(diff / 3600)h \((diff % 3600) / 60)m")
        }

        return .upcoming(name: mainPrayers[0].0, time: formatTimeString(mainPrayers[0].1), timeRemaining: "")
    }

    var dailyTimeline: [DailyPrayerItem] {
        var items: [DailyPrayerItem] = []
        var nextFound = false

        for item in prayerList {
            let date = parsePrayerDate(from: item.time, baseDate: currentTime)
            let isPassed = (date != nil && date! < currentTime && currentTime.timeIntervalSince(date!) > 1200)
            let isCurrent: Bool
            if let d = date {
                let diff = currentTime.timeIntervalSince(d)
                isCurrent = (diff >= 0 && diff <= 1200)
            } else {
                isCurrent = false
            }

            let isNext: Bool
            if !nextFound && date != nil && date! > currentTime {
                isNext = true
                nextFound = true
            } else {
                isNext = false
            }

            items.append(DailyPrayerItem(
                name: item.name,
                rawTime: item.time,
                formattedTime: formatTimeString(item.time),
                icon: item.icon,
                isPassed: isPassed,
                isCurrent: isCurrent,
                isNext: isNext
            ))
        }

        if !nextFound && !items.isEmpty {
            let first = items[0]
            items[0] = DailyPrayerItem(
                name: first.name,
                rawTime: first.rawTime,
                formattedTime: first.formattedTime,
                icon: first.icon,
                isPassed: false,
                isCurrent: false,
                isNext: true
            )
        }

        return items
    }

    private func formatTimeString(_ time: String) -> String {
        let cleanTime = time.components(separatedBy: " ").first ?? time
        if let date = Self.prayerFormatter24.date(from: cleanTime) ?? Self.prayerFormatterSingleHour.date(from: cleanTime) {
            return Self.prayerDisplayFormatter.string(from: date)
        }
        return time
    }

    private var greetingTitle: String {
        let hour = Calendar.current.component(.hour, from: currentTime)
        switch hour {
        case 4..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default: return "Peaceful Night"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    headerSection
                    heroPrayerCard
                    timelineSection
                    quickActionsSection
                    if let recent = recentlyRead {
                        continueReadingCard(recent: recent)
                    }
                    dailyAyahCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
            .background(DeenColor.canvas.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                recentlyRead = RecentlyReadManager.shared.load()
                if prayerManager.prayerTimes.fajr == "--:--" && locationManager.latitude != 0 {
                    prayerManager.fetchPrayerTimes(latitude: locationManager.latitude, longitude: locationManager.longitude)
                }
            }
            .onReceive(timer) { newTime in
                currentTime = newTime
            }
        }
    }

    private var headerSection: some View {
        let hijri = hijriManager.getHijriDate(for: currentTime)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(greetingTitle)
                    .font(DeenType.display(.bold))
                    .foregroundStyle(DeenColor.ink)

                Spacer()

                Text(locationManager.city.isEmpty ? "Makkah" : locationManager.city)
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)
            }

            Text(hijri.formattedEn)
                .font(DeenType.body(.regular))
                .foregroundStyle(DeenColor.ink)
        }
    }

    private var heroPrayerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch currentPrayerStatus {
            case .isNow(let name, let time, let minutesAgo):
                Text("Current Prayer")
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)

                HStack(alignment: .firstTextBaseline) {
                    Text(name)
                        .font(DeenType.display(.bold))
                        .foregroundStyle(DeenColor.ink)
                    Spacer()
                    Text(time)
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(DeenColor.ink)
                }

                Text("Started \(minutesAgo)m ago")
                    .font(DeenType.label(.regular))
                    .foregroundStyle(DeenColor.ink)

            case .upcoming(let name, let time, let remaining):
                Text("Next Prayer")
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)

                HStack(alignment: .firstTextBaseline) {
                    Text(name)
                        .font(DeenType.display(.bold))
                        .foregroundStyle(DeenColor.ink)
                    Spacer()
                    Text(time)
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(DeenColor.ink)
                }

                if !remaining.isEmpty {
                    Text(remaining)
                        .font(DeenType.body(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Today")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)
                Spacer()
                Button("All Timings") {
                    selectedTab = 1
                }
                .font(DeenType.label(.bold))
                .foregroundStyle(DeenColor.terracotta)
                .buttonStyle(.plain)
            }

            VStack(spacing: 8) {
                ForEach(dailyTimeline) { item in
                    HStack(spacing: 12) {
                        Image(systemName: item.icon)
                            .font(DeenType.body(.bold))
                            .foregroundStyle(item.isNext || item.isCurrent ? DeenColor.terracotta : DeenColor.ink)
                            .frame(width: 24)

                        Text(item.name)
                            .font(DeenType.body(item.isNext || item.isCurrent ? .bold : .regular))
                            .foregroundStyle(item.isNext || item.isCurrent ? DeenColor.terracotta : DeenColor.ink)

                        Spacer()

                        Text(item.formattedTime)
                            .font(DeenType.body(item.isNext || item.isCurrent ? .bold : .regular))
                            .foregroundStyle(item.isNext || item.isCurrent ? DeenColor.terracotta : DeenColor.ink)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(DeenColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
    }

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Tools")
                .font(DeenType.heading(.bold))
                .foregroundStyle(DeenColor.ink)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                quickActionButton(title: "Quran", icon: "book.fill") { selectedTab = 2 }
                quickActionButton(title: "Qibla", icon: "location.north.fill") { selectedTab = 4 }
                quickActionButton(title: "Duas", icon: "hands.sparkles.fill") { selectedTab = 3 }
                quickActionButton(title: "Tasbih (\(totalTasbihCount))", icon: "circle.circle.fill") { selectedTab = 5 }
            }
        }
    }

    private func quickActionButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(DeenType.body(.bold))
                    .foregroundStyle(DeenColor.terracotta)
                Text(title)
                    .font(DeenType.body(.bold))
                    .foregroundStyle(DeenColor.ink)
                Spacer()
            }
            .padding(16)
            .background(DeenColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func continueReadingCard(recent: RecentlyRead) -> some View {
        NavigationLink {
            SurahReaderView(
                surah: recent.surah,
                arabicName: SurahNames.name(for: recent.surah),
                resumeVerse: recent.verse
            )
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Continue Reading")
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                    Text("\(recent.surahName), Ayah \(recent.verse)")
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(DeenColor.ink)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(DeenType.body(.bold))
                    .foregroundStyle(DeenColor.terracotta)
            }
            .padding(16)
            .background(DeenColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var dailyAyahCard: some View {
        let ayah = todayAyah
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Ayah of the Day")
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)
                Spacer()
                Text("\(ayah.surah) \(ayah.surahNumber):\(ayah.ayahNumber)")
                    .font(DeenType.label(.regular))
                    .foregroundStyle(DeenColor.ink)
            }

            Text(ayah.arabic)
                .font(DeenType.arabic(22))
                .foregroundStyle(DeenColor.ink)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .multilineTextAlignment(.trailing)

            Text(ayah.translation)
                .font(DeenType.body(.regular))
                .foregroundStyle(DeenColor.ink)

            HStack(spacing: 12) {
                NavigationLink {
                    SurahReaderView(
                        surah: ayah.surahNumber,
                        arabicName: SurahNames.name(for: ayah.surahNumber),
                        highlightVerse: ayah.ayahNumber,
                        resumeVerse: ayah.ayahNumber
                    )
                } label: {
                    Text("Open Surah")
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.terracotta)
                }
                .buttonStyle(.plain)

                Spacer()

                Button(showCopiedBanner ? "Copied" : "Copy") {
                    #if canImport(UIKit)
                    UIPasteboard.general.string = "\(ayah.arabic)\n\n\"\(ayah.translation)\"\nSurah \(ayah.surah) (\(ayah.surahNumber):\(ayah.ayahNumber))"
                    #endif
                    showCopiedBanner = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        showCopiedBanner = false
                    }
                }
                .font(DeenType.label(.bold))
                .foregroundStyle(DeenColor.ink)
                .buttonStyle(.plain)

                ShareLink(item: "\(ayah.arabic)\n\n\"\(ayah.translation)\"\nSurah \(ayah.surah) (\(ayah.surahNumber):\(ayah.ayahNumber))") {
                    Text("Share")
                        .font(DeenType.label(.bold))
                        .foregroundStyle(DeenColor.ink)
                }
            }
        }
        .padding(16)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
