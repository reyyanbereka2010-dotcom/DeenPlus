/**
 * [INPUT]: depends on SwiftUI, HijriCalendarManager, DeenColor, DeenType
 * [OUTPUT]: exports IslamicEventsView
 * [POS]: annual Islamic observances view under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

struct IslamicEventsView: View {

    private let hijriManager = HijriCalendarManager.shared

    var body: some View {
        let current = hijriManager.getHijriDate()

        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(current.formattedAr)
                        .font(DeenType.arabic(24))
                        .foregroundStyle(DeenColor.terracotta)

                    Text(current.formattedEn)
                        .font(DeenType.heading(.bold))
                        .foregroundStyle(DeenColor.ink)

                    if let event = current.event {
                        Text("Today: \(event.title)")
                            .font(DeenType.label(.bold))
                            .foregroundStyle(DeenColor.terracotta)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(DeenColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                Text("Annual Islamic Observances")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.ink)

                ForEach(hijriManager.islamicEvents) { event in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(event.title)
                                .font(DeenType.body(.bold))
                                .foregroundStyle(DeenColor.ink)
                            Spacer()
                            Text("\(event.hijriDay) \(hijriManager.hijriMonthNamesEn[event.hijriMonth - 1])")
                                .font(DeenType.label(.bold))
                                .foregroundStyle(DeenColor.terracotta)
                        }

                        Text(event.description)
                            .font(DeenType.label(.regular))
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
        .navigationTitle("Islamic Events")
        .navigationBarTitleDisplayMode(.inline)
    }
}
