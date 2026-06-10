import SwiftUI

/// Slow, drifting coloured blobs blurred into an ambient Siri-style glow.
/// Sits behind empty-state content. Decorative and non-interactive.
struct SiriGlowBackground: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                blob(Color(red: 0.30, green: 0.65, blue: 1.00), dx: sin(t * 0.50), dy: cos(t * 0.42), size: 320)
                blob(Color(red: 0.70, green: 0.40, blue: 1.00), dx: cos(t * 0.33), dy: sin(t * 0.58), size: 300)
                blob(Color(red: 1.00, green: 0.45, blue: 0.80), dx: sin(t * 0.46 + 1.2), dy: cos(t * 0.52 + 0.7), size: 260)
                blob(Color(red: 0.35, green: 0.95, blue: 0.85), dx: cos(t * 0.40 + 2.0), dy: sin(t * 0.36 + 1.5), size: 240)
            }
            .blur(radius: 70)
            .opacity(0.40)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private func blob(_ color: Color, dx: Double, dy: Double, size: CGFloat) -> some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .offset(x: CGFloat(dx) * 130, y: CGFloat(dy) * 180)
    }
}
