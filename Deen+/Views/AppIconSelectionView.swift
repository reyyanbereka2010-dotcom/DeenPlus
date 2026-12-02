/**
 * [INPUT]: depends on SwiftUI, AppIconManager, DeenColor, DeenType
 * [OUTPUT]: exports AppIconSelectionView and AppIconPreviewBox
 * [POS]: app icon selection screen under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct AppIconSelectionView: View {
    @ObservedObject private var iconManager = AppIconManager.shared

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 8) {
                ForEach(AppIconOption.allCases) { option in
                    Button {
                        triggerHaptic()
                        iconManager.setIcon(option)
                    } label: {
                        HStack(spacing: 14) {
                            AppIconPreviewBox(option: option)

                            Text(option.displayName)
                                .font(DeenType.body(iconManager.selectedOption == option ? .bold : .regular))
                                .foregroundStyle(DeenColor.ink)

                            Spacer()

                            if iconManager.selectedOption == option {
                                Image(systemName: "checkmark")
                                    .font(DeenType.body(.bold))
                                    .foregroundStyle(DeenColor.terracotta)
                            }
                        }
                        .padding(14)
                        .background(DeenColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(DeenColor.canvas.ignoresSafeArea())
        .navigationTitle("App Icon")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func triggerHaptic() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
    }
}

struct AppIconPreviewBox: View {
    let option: AppIconOption

    var body: some View {
        ZStack {
            if let uiImage = UIImage(named: option.assetName) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                Rectangle()
                    .fill(DeenColor.terracotta)
                    .overlay(
                        Image(systemName: "book.fill")
                            .font(DeenType.heading(.bold))
                            .foregroundStyle(DeenColor.onTerracotta)
                    )
            }
        }
        .frame(width: 48, height: 48)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
