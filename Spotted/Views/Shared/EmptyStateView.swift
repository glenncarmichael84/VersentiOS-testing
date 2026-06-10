import SwiftUI

/// A centred empty-state with a holographic placeholder symbol over an ambient
/// Siri glow, plus an optional action area.
struct EmptyStateView<Actions: View>: View {
    let symbol: String
    let title: String
    let message: String
    @ViewBuilder var actions: () -> Actions

    init(
        symbol: String,
        title: String,
        message: String,
        @ViewBuilder actions: @escaping () -> Actions = { EmptyView() }
    ) {
        self.symbol = symbol
        self.title = title
        self.message = message
        self.actions = actions
    }

    var body: some View {
        VStack(spacing: 16) {
            HolographicSymbol(systemName: symbol)
            Text(title)
                .font(.title2.weight(.bold))
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            actions()
                .padding(.top, 4)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SiriGlowBackground())
    }
}

#Preview {
    EmptyStateView(symbol: "car.2", title: "No cars yet", message: "Tap + to photograph your first spot.") {
        Button("Add a Car") {}
            .buttonStyle(.borderedProminent)
    }
}
