import SwiftUI

/// The shared make / model / year / location / notes editor used by both the
/// new-car and edit-car forms. Make and model use cascading searchable pickers;
/// year is optional.
struct VehicleFieldsSection: View {
    @Binding var make: String
    @Binding var model: String
    @Binding var year: Int?
    @Binding var locationText: String
    @Binding var latitude: Double?
    @Binding var longitude: Double?
    @Binding var notes: String

    var locationManager: LocationManager

    @State private var showMakePicker = false
    @State private var showModelPicker = false
    @State private var locating = false

    private let catalog = VehicleCatalog.shared

    private var years: [Int] {
        let upper = Calendar.current.component(.year, from: Date()) + 1
        return Array((1950...upper).reversed())
    }

    var body: some View {
        Group {
            Section("Vehicle") {
                Button { showMakePicker = true } label: {
                    HStack {
                        Text("Make").foregroundStyle(.primary)
                        Spacer()
                        if make.isEmpty {
                            Text("Select").foregroundStyle(.secondary)
                        } else {
                            BrandLogoView(make: make, size: 22)
                            Text(make).foregroundStyle(.secondary)
                        }
                        Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary)
                    }
                }

                Button { showModelPicker = true } label: {
                    HStack {
                        Text("Model").foregroundStyle(.primary)
                        Spacer()
                        Text(model.isEmpty ? "Select" : model).foregroundStyle(.secondary)
                        Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary)
                    }
                }
                .disabled(make.isEmpty)

                Picker("Year", selection: $year) {
                    Text("Not set").tag(Int?.none)
                    ForEach(years, id: \.self) { value in
                        Text(String(value)).tag(Int?.some(value))
                    }
                }
            }

            Section("Location") {
                TextField("Where did you spot it?", text: $locationText)
                Button {
                    locate()
                } label: {
                    Label(locating ? "Locating…" : "Use current location",
                          systemImage: locating ? "location" : "location.fill")
                }
                .disabled(locating)
            }

            Section("Notes") {
                TextField("Optional notes", text: $notes, axis: .vertical)
                    .lineLimit(1...4)
            }
        }
        .onChange(of: make) { _, newMake in
            let models = catalog.models(for: newMake)
            if !model.isEmpty,
               !models.contains(where: { $0.caseInsensitiveCompare(model) == .orderedSame }) {
                model = ""
            }
        }
        .sheet(isPresented: $showMakePicker) {
            SearchablePickerSheet(title: "Make", options: catalog.makeNames, showLogos: true, selection: $make)
        }
        .sheet(isPresented: $showModelPicker) {
            SearchablePickerSheet(title: "Model", options: catalog.models(for: make), selection: $model)
        }
    }

    private func locate() {
        locating = true
        Task {
            let location = await locationManager.currentLocation()
            if let location {
                latitude = location.coordinate.latitude
                longitude = location.coordinate.longitude
                if let text = await LocationManager.describe(location) {
                    locationText = text
                }
            }
            locating = false
        }
    }
}
