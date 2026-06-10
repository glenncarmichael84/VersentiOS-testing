import SwiftUI
import SwiftData

@main
struct SpottedApp: App {
    let container: ModelContainer
    @State private var settings = AppSettings()

    init() {
        do {
            let schema = Schema([Car.self, Photo.self])
            // Local-first storage. To turn on iCloud sync later:
            //   1. Add the iCloud capability (CloudKit) in Signing & Capabilities.
            //   2. Change `cloudKitDatabase: .none` to `.automatic` below.
            // CloudKit requires a paid Apple Developer Program membership.
            let config = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .none
            )
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create the Spotted data store: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(settings)
        }
        .modelContainer(container)
    }
}
