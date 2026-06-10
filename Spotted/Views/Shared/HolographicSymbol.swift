import SwiftUI

/// An SF Symbol with an animated iridescent "hologram" fill and a soft,
/// Siri-like coloured glow. Used for placeholder icons on empty pages.
struct HolographicSymbol: View {
    let systemName: String
    var size: CGFloat = 76

    private let palette: [Color] = [
        Color(red: 0.36, green: 0.85, blue: 1.00),
        Color(red: 0.52, green: 0.56, blue: 1.00),
        Color(red: 0.80, green: 0.46, blue: 1.00),
        Color(red: 1.00, green: 0.46, blue: 0.86),
        Color(red: 1.00, green: 0.72, blue: 0.42),
        Color(red: 0.52, green: 1.00, blue: 0.84),
        Color(red: 0.36, green: 0.85, blue: 1.00)
    ]

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            let angle = Angle.degrees((t * 34).truncatingRemainder(dividingBy: 360))
            let pulse = 0.5 + 0.5 * sin(t * 1.5)
            let sweep = CGFloat(sin(t * 0.8))

            base
                .foregroundStyle(AngularGradient(colors: palette, center: .center, angle: angle))
                .overlay {
                    Rectangle()
                        .fill(LinearGradient(
                            colors: [.clear, .white.opacity(0.85), .clear],
                            startPoint: .leading, endPoint: .trailing))
                        .frame(width: size * 1.6, height: size * 2.2)
                        .rotationEffect(.degrees(24))
                        .offset(x: sweep * size)
                        .blendMode(.screen)
                        .mask { base }
                }
                .shadow(color: Color(red: 0.45, green: 0.60, blue: 1.0).opacity(0.5 * pulse + 0.2), radius: 16)
                .shadow(color: Color(red: 1.0, green: 0.45, blue: 0.85).opacity(0.35 * pulse + 0.1), radius: 28)
        }
        .frame(width: size * 1.3, height: size * 1.3)
        .accessibilityHidden(true)
    }

    private var base: some View {
        Image(systemName: systemName)
            .font(.system(size: size, weight: .semibold))
            .symbolRenderingMode(.monochrome)
    }
}

#Preview {
    HolographicSymbol(systemName: "car.2.fill")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
}
