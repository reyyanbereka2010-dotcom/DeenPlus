/**
 * [INPUT]: depends on SwiftUI, QiblaManager, QiblaSettings, DeenColor, DeenType
 * [OUTPUT]: exports QiblaCompassDiscView with minimal compass dial and Qibla pointer
 * [POS]: Qibla compass renderer under Deen+/Views/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

struct QiblaCompassDiscView: View {
    @ObservedObject var qiblaManager: QiblaManager
    let dialStyle: QiblaCompassDialStyle
    let needleStyle: QiblaNeedleStyle
    let showLevel: Bool
    let accentColor: Color

    private let discSize: CGFloat = 240

    var body: some View {
        ZStack {
            Circle()
                .fill(DeenColor.surface)
                .frame(width: discSize, height: discSize)

            ZStack {
                Text("N")
                    .font(DeenType.label(.bold))
                    .foregroundStyle(DeenColor.terracotta)
                    .offset(y: -(discSize / 2 - 22))
                Text("S")
                    .font(DeenType.label(.regular))
                    .foregroundStyle(DeenColor.ink)
                    .offset(y: (discSize / 2 - 22))
                Text("E")
                    .font(DeenType.label(.regular))
                    .foregroundStyle(DeenColor.ink)
                    .offset(x: (discSize / 2 - 22))
                Text("W")
                    .font(DeenType.label(.regular))
                    .foregroundStyle(DeenColor.ink)
                    .offset(x: -(discSize / 2 - 22))

                Rectangle()
                    .fill(DeenColor.terracotta)
                    .frame(width: 4, height: 18)
                    .offset(y: -(discSize / 2 - 4))
                    .rotationEffect(.degrees(qiblaManager.qiblaDirection))
            }
            .frame(width: discSize, height: discSize)
            .rotationEffect(.degrees(-qiblaManager.continuousHeading))

            Image(systemName: "location.north.fill")
                .font(DeenType.display(.bold))
                .foregroundStyle(qiblaManager.isFacingQibla ? DeenColor.terracotta : DeenColor.ink)
                .rotationEffect(.degrees(qiblaManager.continuousNeedleAngle))

            Rectangle()
                .fill(qiblaManager.isFacingQibla ? DeenColor.terracotta : DeenColor.ink)
                .frame(width: 4, height: 14)
                .offset(y: -(discSize / 2 + 10))
        }
        .frame(width: discSize + 24, height: discSize + 24)
    }
}
