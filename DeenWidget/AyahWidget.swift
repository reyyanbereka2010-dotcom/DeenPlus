/**
 * [INPUT]: depends on WidgetKit, SwiftUI, DeenColor, DeenType
 * [OUTPUT]: exports AyahEntry, AyahTimelineProvider, AyahWidgetEntryView, and AyahWidget
 * [POS]: Daily Ayah home-screen widget under DeenWidget/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import WidgetKit
import SwiftUI

struct AyahEntry: TimelineEntry {
    let date: Date
    let arabic: String
    let translation: String
    let reference: String
}

struct AyahTimelineProvider: TimelineProvider {
    private let sampleAyahs: [(arabic: String, translation: String, reference: String)] = [
        ("فَإِنَّ مَعَ الْعُسْرِ يُسْرًا", "For indeed, with hardship will be ease.", "Ash-Sharh 94:5"),
        ("أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ", "Unquestionably, by the remembrance of Allah hearts are assured.", "Ar-Ra'd 13:28"),
        ("لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا", "Allah does not charge a soul except within its capacity.", "Al-Baqarah 2:286"),
        ("وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ", "And He is with you wherever you are.", "Al-Hadid 57:4"),
        ("فَاذْكُرُونِي أَذْكُرْكُمْ", "So remember Me; I will remember you.", "Al-Baqarah 2:152")
    ]

    func placeholder(in context: Context) -> AyahEntry {
        AyahEntry(
            date: Date(),
            arabic: sampleAyahs[0].arabic,
            translation: sampleAyahs[0].translation,
            reference: sampleAyahs[0].reference
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (AyahEntry) -> Void) {
        completion(entry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AyahEntry>) -> Void) {
        let now = Date()
        let entry = entry(for: now)
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 4, to: now) ?? now.addingTimeInterval(14400)
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func entry(for date: Date) -> AyahEntry {
        let dayIndex = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 0
        let pick = sampleAyahs[dayIndex % sampleAyahs.count]
        return AyahEntry(
            date: date,
            arabic: pick.arabic,
            translation: pick.translation,
            reference: pick.reference
        )
    }
}

struct AyahWidgetEntryView: View {
    var entry: AyahEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(entry.reference)
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)
                Spacer()
                Image(systemName: "book.closed.fill")
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)
            }

            Spacer(minLength: 0)

            Text(entry.arabic)
                .font(DeenType.arabic(family == .systemSmall ? 18 : 22))
                .foregroundStyle(DeenColor.ink)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .lineLimit(family == .systemSmall ? 2 : 3)

            if family != .systemSmall {
                Text(entry.translation)
                    .font(DeenType.body(.regular))
                    .foregroundStyle(DeenColor.ink)
                    .lineLimit(3)
            }
        }
        .padding(16)
        .containerBackground(DeenColor.canvas, for: .widget)
    }
}

struct AyahWidget: Widget {
    let kind: String = "AyahWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AyahTimelineProvider()) { entry in
            AyahWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Daily Ayah")
        .description("Reflect on a Quranic verse on your Home Screen.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
