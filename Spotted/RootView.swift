import SwiftUI

/// The tab shell. Native iOS tab bar, which renders with Liquid Glass on iOS 26.
struct RootView: View {
    var body: some View {
        TabView {
            Tab("My Stats", systemImage: "chart.bar.xaxis") {
                HomeView()
            }
            Tab("My Cars", systemImage: "car.2.fill") {
                MyCarsView()
            }
            Tab("Friends", systemImage: "person.2.fill") {
                FriendsView()
            }
            Tab("Settings", systemImage: "gearshape") {
                SettingsView()
            }
        }
    }
}

#Preview {
    RootView()
        .environment(AppSettings())
        .modelContainer(PreviewData.container)
}
