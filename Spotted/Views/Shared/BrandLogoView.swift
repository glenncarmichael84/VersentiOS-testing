import SwiftUI
import UIKit

/// Shows a manufacturer logo from the asset catalogue, falling back to a
/// brand-tinted SF Symbol when no logo image has been added.
struct BrandLogoView: View {
    let make: String?
    var size: CGFloat = 34

    var body: some View {
        ZStack {
            if let make, let image = UIImage(named: BrandStyle.logoAssetName(for: make)) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .padding(size * 0.1)
            } else {
                Circle()
                    .fill(BrandStyle.color(for: make).opacity(0.18))
                Image(systemName: "car.side.fill")
                    .font(.system(size: size * 0.46))
                    .foregroundStyle(BrandStyle.color(for: make))
            }
        }
        .frame(width: size, height: size)
        .accessibilityLabel(make.map { "\($0) logo" } ?? "Unknown make")
    }
}

#Preview {
    HStack(spacing: 16) {
        BrandLogoView(make: "Toyota")
        BrandLogoView(make: "Ferrari")
        BrandLogoView(make: nil)
    }
    .padding()
}
