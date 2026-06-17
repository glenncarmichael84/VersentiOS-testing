import SwiftUI

/// One achievement as a glass tile: vibrant when earned, dimmed with a lock and
/// progress when not.
struct BadgeTile: View {
    let badge: Badge

    private let earnedGradient = LinearGradient(
        colors: [
            Color(red: 0.36, green: 0.82, blue: 1.00),
            Color(red: 0.62, green: 0.52, blue: 1.00),
            Color(red: 1.00, green: 0.48, blue: 0.86)
        ],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    var body: some View {
        VStack(spacing: 8) {
            medal
            Text(badge.title)
                .font(.caption.weight(.semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(badge.isEarned ? .primary : .secondary)
                .lineLimit(2)
                .frame(height: 32, alignment: .top)
            footer
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 158)
        .glassCard(cornerRadius: 18, padding: 12)
        .opacity(badge.isEarned ? 1 : 0.85)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(badge.title), \(badge.isEarned ? "earned" : "locked")")
    }

    private var medal: some View {
        ZStack {
            Circle()
                .fill(badge.isEarned ? AnyShapeStyle(earnedGradient) : AnyShapeStyle(Color.secondary.opacity(0.18)))
                .frame(width: 58, height: 58)
                .shadow(color: badge.isEarned ? Color(red: 0.6, green: 0.5, blue: 1).opacity(0.45) : .clear, radius: 8)
            Image(systemName: badge.symbol)
                .font(.title2)
                .foregroundStyle(badge.isEarned ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary))
        }
        .overlay(alignment: .bottomTrailing) {
            if !badge.isEarned {
                Image(systemName: "lock.fill")
                    .font(.caption2)
                    .padding(4)
                    .background(.ultraThinMaterial, in: Circle())
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var footer: some View {
        if badge.isEarned {
            Label("Earned", systemImage: "checkmark.seal.fill")
                .font(.caption2)
                .foregroundStyle(.green)
        } else if let progress = badge.progress, let text = badge.progressText {
            VStack(spacing: 4) {
                ProgressView(value: progress)
                    .tint(.accentColor)
                Text(text)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        } else {
            Text(badge.detail)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
        }
    }
}

#Preview {
    HStack {
        BadgeTile(badge: Badge(id: "a", title: "Supercar Hunter", detail: "Spot an exotic.", symbol: "flame.fill", isEarned: true))
        BadgeTile(badge: Badge(id: "b", title: "Collector", detail: "Spot 25 cars.", symbol: "car.2.fill", isEarned: false, progress: 0.4, progressText: "10 / 25"))
    }
    .padding()
}
