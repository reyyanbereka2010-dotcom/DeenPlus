/**
 * [INPUT]: depends on SwiftUI, DeenColor, and DeenType
 * [OUTPUT]: exports static AppLaunchSplashView
 * [POS]: static splash view under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

struct AppLaunchSplashView: View {
    @Binding var isAnimating: Bool

    var body: some View {
        ZStack {
            DeenColor.canvas
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Text("Deen+")
                    .font(DeenType.display(.bold))
                    .foregroundStyle(DeenColor.ink)

                Text("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ")
                    .font(DeenType.arabic(20))
                    .foregroundStyle(DeenColor.terracotta)
            }
        }
        .onTapGesture {
            isAnimating = false
        }
        .onAppear {
            isAnimating = false
        }
    }
}
