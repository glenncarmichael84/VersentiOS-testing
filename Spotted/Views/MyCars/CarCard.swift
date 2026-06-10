import SwiftUI
import UIKit

/// A single car presented as a glass card: thumbnail, logo, make, model/year,
/// and where it was spotted.
struct CarCard: View {
    let car: Car

    var body: some View {
        HStack(spacing: 14) {
            thumbnail
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    BrandLogoView(make: car.make, size: 26)
                    Text(car.displayMake)
                        .font(.headline)
                        .foregroundStyle(.primary)
                }
                if !car.subtitle.isEmpty {
                    Text(car.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                if let location = car.locationText, !location.isEmpty {
                    Label(location, systemImage: "mappin.and.ellipse")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .glassCard(cornerRadius: 20)
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let data = car.orderedPhotos.first?.imageData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 78, height: 78)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(BrandStyle.color(for: car.make).opacity(0.15))
                .frame(width: 78, height: 78)
                .overlay(
                    Image(systemName: "car.fill")
                        .font(.title2)
                        .foregroundStyle(BrandStyle.color(for: car.make))
                )
        }
    }
}
