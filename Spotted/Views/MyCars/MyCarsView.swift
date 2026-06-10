import SwiftUI
import SwiftData

struct MyCarsView: View {
    @Query(sort: \Car.capturedAt, order: .reverse) private var cars: [Car]
    @Environment(\.modelContext) private var context

    @State private var showAdd = false
    @State private var searchText = ""
    @State private var makeFilter: String?
    @State private var sort: SortOption = .newest

    enum SortOption: String, CaseIterable, Identifiable {
        case newest = "Newest"
        case oldest = "Oldest"
        case make = "Make"
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            Group {
                if cars.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .navigationTitle("My Cars")
            .navigationDestination(for: Car.self) { car in
                CarDetailView(car: car)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { filterMenu }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add a car")
                }
            }
            .fullScreenCover(isPresented: $showAdd) {
                AddCarFlow()
            }
        }
    }

    private var list: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filtered) { car in
                    NavigationLink(value: car) {
                        CarCard(car: car)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            delete(car)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
        .searchable(text: $searchText, prompt: "Search make, model or place")
        .overlay {
            if filtered.isEmpty {
                ContentUnavailableView.search(text: searchText)
            }
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker("Sort", selection: $sort) {
                ForEach(SortOption.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            if !presentMakes.isEmpty {
                Divider()
                Picker("Make", selection: $makeFilter) {
                    Text("All makes").tag(String?.none)
                    ForEach(presentMakes, id: \.self) { make in
                        Text(make).tag(String?.some(make))
                    }
                }
            }
        } label: {
            Image(systemName: makeFilter == nil
                  ? "line.3.horizontal.decrease.circle"
                  : "line.3.horizontal.decrease.circle.fill")
        }
        .accessibilityLabel("Filter and sort")
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No cars yet", systemImage: "car.2")
        } description: {
            Text("Tap + to photograph your first spot.")
        } actions: {
            Button {
                showAdd = true
            } label: {
                Label("Add a Car", systemImage: "camera")
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var filtered: [Car] {
        var result = cars
        if let makeFilter {
            result = result.filter { $0.make == makeFilter }
        }
        let query = searchText.trimmingCharacters(in: .whitespaces)
        if !query.isEmpty {
            result = result.filter {
                ($0.make ?? "").localizedCaseInsensitiveContains(query) ||
                ($0.model ?? "").localizedCaseInsensitiveContains(query) ||
                ($0.locationText ?? "").localizedCaseInsensitiveContains(query)
            }
        }
        switch sort {
        case .newest: result.sort { $0.capturedAt > $1.capturedAt }
        case .oldest: result.sort { $0.capturedAt < $1.capturedAt }
        case .make: result.sort { ($0.make ?? "~") < ($1.make ?? "~") }
        }
        return result
    }

    private var presentMakes: [String] {
        Array(Set(cars.compactMap { ($0.make?.isEmpty == false) ? $0.make : nil })).sorted()
    }

    private func delete(_ car: Car) {
        context.delete(car)
        try? context.save()
    }
}

#Preview {
    MyCarsView()
        .environment(AppSettings())
        .modelContainer(PreviewData.container)
}
