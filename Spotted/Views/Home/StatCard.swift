import SwiftUI

/// A compact glass tile for a single statistic.
struct StatCard: View {
    let title: String
    let value: String
    var caption: String?
    var systemImage: String?
    var tint: Color = .accentColor
    var logoMake: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            icon
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if let caption {
                Text(caption)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
        .glassCard()
    }

    @ViewBuilder
    private var icon: some View {
        if let logoMake {
            BrandLogoView(make: logoMake, size: 28)
        } else if let systemImage {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(tint)
        }
    }
}
