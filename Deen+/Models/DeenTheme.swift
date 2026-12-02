/**
 * [INPUT]: depends on SwiftUI and UIKit dynamic color traits
 * [OUTPUT]: exports DeenColor and DeenType enforcing the 2-color, 3-shade, 4-scale, Regular/Bold design system
 * [POS]: central visual design tokens under Deen+/Models/, shared with DeenWidget
 * [PROTOCOL]: Update this header on change, then check AGENTS.md
 */

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum DeenColor {
    static let terracotta = adaptive(
        light: (0.788, 0.392, 0.259),
        dark: (0.851, 0.467, 0.341)
    )

    static let canvas = adaptive(
        light: (0.980, 0.973, 0.961),
        dark: (0.078, 0.078, 0.075)
    )

    static let surface = adaptive(
        light: (0.937, 0.925, 0.902),
        dark: (0.129, 0.125, 0.118)
    )

    static let ink = adaptive(
        light: (0.110, 0.106, 0.098),
        dark: (0.957, 0.945, 0.918)
    )

    static let onTerracotta = Color(red: 0.980, green: 0.973, blue: 0.961)

    private static func adaptive(
        light: (CGFloat, CGFloat, CGFloat),
        dark: (CGFloat, CGFloat, CGFloat)
    ) -> Color {
        #if canImport(UIKit)
        return Color(uiColor: UIColor { traits in
            let rgb = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: rgb.0, green: rgb.1, blue: rgb.2, alpha: 1.0)
        })
        #else
        return Color(red: light.0, green: light.1, blue: light.2)
        #endif
    }
}

enum DeenType {
    private static func cut(_ weight: Font.Weight) -> Font.Weight {
        weight == .bold ? .bold : .regular
    }

    static func display(_ weight: Font.Weight = .bold) -> Font {
        .system(size: 32, weight: cut(weight), design: .default)
    }

    static func heading(_ weight: Font.Weight = .bold) -> Font {
        .system(size: 20, weight: cut(weight), design: .default)
    }

    static func body(_ weight: Font.Weight = .regular) -> Font {
        .system(size: 16, weight: cut(weight), design: .default)
    }

    static func label(_ weight: Font.Weight = .regular) -> Font {
        .system(size: 13, weight: cut(weight), design: .default)
    }

    static func arabic(_ size: CGFloat = 24) -> Font {
        .custom("KFGQPC Uthmanic Script HAFS Regular", size: size)
    }
}
