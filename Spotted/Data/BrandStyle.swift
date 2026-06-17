import SwiftUI
import UIKit

/// Maps a manufacturer name to a logo asset name and a signature colour.
/// Drop logo images named `logo-<slug>` (e.g. `logo-toyota`) into
/// `Assets.xcassets/Logos`; `BrandLogoView` falls back to a tinted SF Symbol
/// when no image is present.
enum BrandStyle {

    static func slug(_ make: String) -> String {
        make.lowercased()
            .replacingOccurrences(of: "-", with: " ")
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: "-")
    }

    static func logoAssetName(for make: String) -> String {
        "logo-" + slug(make)
    }

    static func color(for make: String?) -> Color {
        guard let make, !make.isEmpty else { return .secondary }
        let base = palette[slug(make)] ?? deterministicColor(for: make)
        return adaptive(base)
    }

    /// Keeps a brand colour legible in both appearances: lightens very dark
    /// colours in dark mode, darkens near-white colours in light mode.
    private static func adaptive(_ color: Color) -> Color {
        let resolved = UIColor(color)
        return Color(UIColor { traits in
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 1
            guard resolved.getRed(&r, green: &g, blue: &b, alpha: &a) else { return resolved }
            let luminance = 0.299 * r + 0.587 * g + 0.114 * b
            if traits.userInterfaceStyle == .dark, luminance < 0.35 {
                let f: CGFloat = 0.5
                return UIColor(red: r + (1 - r) * f, green: g + (1 - g) * f, blue: b + (1 - b) * f, alpha: a)
            }
            if traits.userInterfaceStyle != .dark, luminance > 0.82 {
                let f: CGFloat = 0.25
                return UIColor(red: r * (1 - f), green: g * (1 - f), blue: b * (1 - f), alpha: a)
            }
            return resolved
        })
    }

    private static func deterministicColor(for make: String) -> Color {
        // Stable across launches (unlike Hasher), so a brand keeps its colour.
        let sum = make.lowercased().unicodeScalars.reduce(0) { $0 &+ Int($1.value) &* 31 }
        let hue = Double(((sum % 360) + 360) % 360) / 360.0
        return Color(hue: hue, saturation: 0.52, brightness: 0.72)
    }

    private static let palette: [String: Color] = [
        "ferrari": Color(red: 0.86, green: 0.08, blue: 0.10),
        "lamborghini": Color(red: 0.95, green: 0.70, blue: 0.00),
        "porsche": Color(red: 0.78, green: 0.62, blue: 0.30),
        "toyota": Color(red: 0.90, green: 0.10, blue: 0.13),
        "lexus": Color(red: 0.10, green: 0.12, blue: 0.16),
        "honda": Color(red: 0.85, green: 0.10, blue: 0.13),
        "mazda": Color(red: 0.10, green: 0.18, blue: 0.35),
        "nissan": Color(red: 0.78, green: 0.10, blue: 0.16),
        "subaru": Color(red: 0.05, green: 0.30, blue: 0.65),
        "mitsubishi": Color(red: 0.86, green: 0.08, blue: 0.10),
        "ford": Color(red: 0.00, green: 0.32, blue: 0.62),
        "holden": Color(red: 0.85, green: 0.66, blue: 0.13),
        "chevrolet": Color(red: 0.93, green: 0.66, blue: 0.13),
        "tesla": Color(red: 0.80, green: 0.10, blue: 0.13),
        "bmw": Color(red: 0.04, green: 0.40, blue: 0.69),
        "mercedes-benz": Color(red: 0.20, green: 0.22, blue: 0.24),
        "audi": Color(red: 0.75, green: 0.10, blue: 0.14),
        "volkswagen": Color(red: 0.05, green: 0.30, blue: 0.62),
        "volvo": Color(red: 0.20, green: 0.34, blue: 0.52),
        "hyundai": Color(red: 0.00, green: 0.30, blue: 0.55),
        "kia": Color(red: 0.74, green: 0.10, blue: 0.16),
        "jeep": Color(red: 0.18, green: 0.36, blue: 0.20),
        "land-rover": Color(red: 0.18, green: 0.36, blue: 0.24),
        "jaguar": Color(red: 0.10, green: 0.30, blue: 0.20),
        "mini": Color(red: 0.80, green: 0.12, blue: 0.16),
        "alfa-romeo": Color(red: 0.55, green: 0.07, blue: 0.13),
        "fiat": Color(red: 0.66, green: 0.10, blue: 0.16),
        "renault": Color(red: 0.95, green: 0.78, blue: 0.00),
        "peugeot": Color(red: 0.10, green: 0.16, blue: 0.30),
        "bentley": Color(red: 0.10, green: 0.28, blue: 0.20),
        "aston-martin": Color(red: 0.05, green: 0.36, blue: 0.34),
        "mclaren": Color(red: 0.95, green: 0.50, blue: 0.00),
        "rolls-royce": Color(red: 0.20, green: 0.10, blue: 0.30)
    ]
}
