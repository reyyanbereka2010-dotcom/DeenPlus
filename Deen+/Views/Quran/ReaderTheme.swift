/**
 * [INPUT]: depends on SwiftUI and DeenColor
 * [OUTPUT]: exports ReaderTheme constrained to the 2-color, 3-shade palette
 * [POS]: Quran reader theme selector under Deen+/Views/Quran/
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI

enum ReaderTheme: String, CaseIterable, Identifiable, Sendable {
    case standard = "standard"
    case terracotta = "terracotta"

    init?(rawValue: String) {
        switch rawValue {
        case "terracotta":
            self = .terracotta
        default:
            self = .standard
        }
    }

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .standard: return "Paper"
        case .terracotta: return "Terracotta"
        }
    }

    var shortName: String { displayName }

    var icon: String {
        switch self {
        case .standard: return "doc.plaintext"
        case .terracotta: return "book.closed.fill"
        }
    }

    func backgroundColor(colorScheme: ColorScheme) -> Color {
        DeenColor.canvas
    }

    func cardBackgroundColor(colorScheme: ColorScheme) -> Color {
        DeenColor.surface
    }

    func cardBorderColor(colorScheme: ColorScheme) -> Color {
        Color.clear
    }

    func primaryTextColor(colorScheme: ColorScheme) -> Color {
        DeenColor.ink
    }

    func secondaryTextColor(colorScheme: ColorScheme) -> Color {
        DeenColor.ink
    }

    func accentColor(colorScheme: ColorScheme) -> Color {
        DeenColor.terracotta
    }
}
