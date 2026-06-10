import SwiftUI

/// The three-tab shell. Uses the native iOS tab bar, which renders with
/// Liquid Glass automatically on iOS 26.
struct RootView: View {
    var body: some View {
        TabView {
            Tab("Home", systemImage: "chart.bar.xaxis") {
                HomeView()
            }
            Tab("My Cars", systemImage: "car.2.fill") {
                MyCarsView()
            }
            Tab("Friends", systemImage: "person.2.fill") {
                FriendsView()
            }
        }
    }
}

#Preview {
    RootView()
        .environment(AppSettings())
        .modelContainer(PreviewData.container)
}
