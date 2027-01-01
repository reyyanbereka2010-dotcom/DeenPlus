/**
 * [INPUT]: depends on SwiftUI and DeenColor
 * [OUTPUT]: exports AppAccentColor restricted to the terracotta accent
 * [POS]: accent color configuration under Deen+/Models/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

enum AppAccentColor: String, CaseIterable, Identifiable, Sendable {
    case terracotta = "terracotta"

    init?(rawValue: String) {
        self = .terracotta
    }

    var id: String { rawValue }

    var displayName: String { "Terracotta" }

    var color: Color { DeenColor.terracotta }

    var icon: String { "circle.fill" }
}
