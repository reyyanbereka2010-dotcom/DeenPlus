/**
 * [INPUT]: depends on SwiftUI, DeenColor, DeenType
 * [OUTPUT]: exports QuranToolbar
 * [POS]: reader typography toolbar under Deen+/Views/Quran/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

struct QuranToolbar: View {
    @Binding var arabicSize: CGFloat
    @Binding var showTranslation: Bool

    var body: some View {
        HStack(spacing: 12) {
            Button {
                if arabicSize > 28 {
                    arabicSize -= 2
                }
            } label: {
                Text("A-")
                    .font(DeenType.body(.bold))
                    .frame(width: 44, height: 40)
                    .background(DeenColor.canvas)
                    .foregroundStyle(DeenColor.terracotta)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)

            Text("\(Int(arabicSize))")
                .font(DeenType.label(.bold))
                .foregroundStyle(DeenColor.ink)
                .frame(width: 32)

            Button {
                if arabicSize < 60 {
                    arabicSize += 2
                }
            } label: {
                Text("A+")
                    .font(DeenType.body(.bold))
                    .frame(width: 44, height: 40)
                    .background(DeenColor.canvas)
                    .foregroundStyle(DeenColor.terracotta)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                showTranslation.toggle()
            } label: {
                Image(systemName: showTranslation ? "globe" : "eye.slash")
                    .font(DeenType.heading(.bold))
                    .foregroundStyle(DeenColor.terracotta)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(DeenColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}
