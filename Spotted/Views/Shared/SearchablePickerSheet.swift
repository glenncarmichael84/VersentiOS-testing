import SwiftUI

/// A searchable list for choosing a string value, with an optional "use what I
/// typed" row so the bundled catalogue never blocks an entry.
struct SearchablePickerSheet: View {
    let title: String
    let options: [String]
    var showLogos = false
    var allowCustom = true
    @Binding var selection: String

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var filtered: [String] {
        guard !trimmedQuery.isEmpty else { return options }
        return options.filter { $0.localizedCaseInsensitiveContains(trimmedQuery) }
    }

    private var exactMatchExists: Bool {
        options.contains { $0.caseInsensitiveCompare(trimmedQuery) == .orderedSame }
    }

    var body: some View {
        NavigationStack {
            List {
                if allowCustom, !trimmedQuery.isEmpty, !exactMatchExists {
                    Button {
                        choose(trimmedQuery)
                    } label: {
                        Label("Use \u{201C}\(trimmedQuery)\u{201D}", systemImage: "plus.circle")
                    }
                }
                ForEach(filtered, id: \.self) { option in
                    Button {
                        choose(option)
                    } label: {
                        HStack(spacing: 12) {
                            if showLogos { BrandLogoView(make: option, size: 26) }
                            Text(option).foregroundStyle(.primary)
                            Spacer()
                            if option.caseInsensitiveCompare(selection) == .orderedSame {
                                Image(systemName: "checkmark").foregroundStyle(.tint)
                            }
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: "Search")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func choose(_ value: String) {
        selection = value
        dismiss()
    }
}
