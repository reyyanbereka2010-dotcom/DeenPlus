/**
 * [INPUT]: depends on SwiftUI, SurahMetadata, DeenColor, DeenType
 * [OUTPUT]: exports SurahHeader
 * [POS]: Surah header banner inside SurahReaderView under Deen+/Views/Quran/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

struct SurahHeader: View {
    let surah: Int
    let arabicName: String

    var body: some View {
        let metadata = SurahMetadata.get(surah)

        VStack(spacing: 12) {
            Text(arabicName)
                .font(DeenType.arabic(34))
                .foregroundStyle(DeenColor.terracotta)

            Text(metadata.englishName)
                .font(DeenType.heading(.bold))
                .foregroundStyle(DeenColor.ink)

            Text("\(metadata.englishTranslation) · \(metadata.revelationPlace) · \(metadata.totalAyahs) Ayahs")
                .font(DeenType.label(.regular))
                .foregroundStyle(DeenColor.ink)

            if surah != 9 {
                Text("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ")
                    .font(DeenType.arabic(24))
                    .foregroundStyle(DeenColor.ink)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
