import SwiftUI

/// Placeholder tab. Friends and shared collections are a future feature.
struct FriendsView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("Friends", systemImage: "person.2.fill")
            } description: {
                Text("Coming soon. You'll be able to add friends and see the cars they've spotted.")
            }
            .navigationTitle("Friends")
        }
    }
}

#Preview {
    FriendsView()
}
