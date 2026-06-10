import SwiftUI
import SwiftData
import PhotosUI
import UIKit

/// Details form for a freshly captured car. Runs AI identification and a
/// location lookup on appear, prefilling empty fields.
struct NewCarView: View {
    var onDone: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(AppSettings.self) private var settings

    @State private var images: [UIImage]
    @State private var make = ""
    @State private var model = ""
    @State private var year: Int?
    @State private var locationText = ""
    @State private var latitude: Double?
    @State private var longitude: Double?
    @State private var notes = ""

    @State private var aiMake: String?
    @State private var aiModel: String?
    @State private var aiYear: Int?
    @State private var aiConfidence: Double?
    @State private var identifyState: IdentifyState = .idle

    @State private var addItems: [PhotosPickerItem] = []
    @State private var showCamera = false

    private let locationManager = LocationManager()

    enum IdentifyState: Equatable {
        case idle, loading, done, failed(String)
    }

    init(images: [UIImage], onDone: @escaping () -> Void) {
        self.onDone = onDone
        _images = State(initialValue: images)
    }

    var body: some View {
        NavigationStack {
            Form {
                photosSection
                identifySection
                VehicleFieldsSection(
                    make: $make, model: $model, year: $year,
                    locationText: $locationText, latitude: $latitude, longitude: $longitude,
                    notes: $notes, locationManager: locationManager
                )
            }
            .navigationTitle("New Car")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onDone() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.disabled(images.isEmpty)
                }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { image in
                    images.append(image)
                    showCamera = false
                } onCancel: {
                    showCamera = false
                }
                .ignoresSafeArea()
            }
            .onChange(of: addItems) { _, items in
                Task { await loadAdded(items) }
            }
            .task {
                await runIdentify()
                await autoLocate()
            }
        }
    }

    // MARK: Sections

    private var photosSection: some View {
        Section("Photos") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 96, height: 96)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(alignment: .topTrailing) {
                                Button {
                                    images.remove(at: index)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.white, .black.opacity(0.45))
                                        .padding(4)
                                }
                            }
                    }
                }
                .padding(.vertical, 4)
            }
            HStack {
                PhotosPicker(selection: $addItems, maxSelectionCount: 5, matching: .images) {
                    Label("Add Photos", systemImage: "photo.badge.plus")
                }
                if CameraPicker.isAvailable {
                    Spacer()
                    Button {
                        showCamera = true
                    } label: {
                        Label("Take Photo", systemImage: "camera")
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var identifySection: some View {
        switch identifyState {
        case .loading:
            Section {
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Identifying with AI…").foregroundStyle(.secondary)
                }
            }
        case .done:
            if let aiMake, !aiMake.isEmpty {
                Section {
                    HStack {
                        Image(systemName: "sparkles").foregroundStyle(.tint)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("AI suggests \(aiMake)\(aiModel.map { " \($0)" } ?? "")")
                                .font(.subheadline)
                            if let aiConfidence {
                                Text("Confidence \(Int(aiConfidence * 100))%")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        case .failed(let message):
            Section {
                Label(message, systemImage: "exclamationmark.triangle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        case .idle:
            if !settings.hasAPIKey {
                Section {
                    Label("Add a Claude API key in Settings to auto-identify cars.",
                          systemImage: "key")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: Actions

    private func runIdentify() async {
        guard settings.hasAPIKey, !images.isEmpty else { return }
        identifyState = .loading
        let payload = images.compactMap { $0.jpegForStorage() }
        do {
            let result = try await ClaudeClient.shared.identify(images: payload)
            aiMake = result.make
            aiModel = result.model
            aiYear = result.year
            aiConfidence = result.confidence
            if make.isEmpty, let suggested = result.make {
                make = VehicleCatalog.shared.canonicalMake(suggested) ?? suggested
            }
            if model.isEmpty, let suggested = result.model { model = suggested }
            if year == nil { year = result.year }
            identifyState = .done
        } catch {
            identifyState = .failed(error.localizedDescription)
        }
    }

    private func autoLocate() async {
        guard locationText.isEmpty else { return }
        guard let location = await locationManager.currentLocation() else { return }
        latitude = location.coordinate.latitude
        longitude = location.coordinate.longitude
        if let text = await LocationManager.describe(location) {
            locationText = text
        }
    }

    private func loadAdded(_ items: [PhotosPickerItem]) async {
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                images.append(image)
            }
        }
        addItems = []
    }

    private func save() {
        let car = Car()
        car.make = make.isEmpty ? nil : make
        car.model = model.isEmpty ? nil : model
        car.year = year
        car.locationText = locationText.isEmpty ? nil : locationText
        car.latitude = latitude
        car.longitude = longitude
        car.notes = notes.isEmpty ? nil : notes
        car.aiMake = aiMake
        car.aiModel = aiModel
        car.aiYear = aiYear
        car.aiConfidence = aiConfidence

        context.insert(car)
        for (index, image) in images.enumerated() {
            guard let data = image.jpegForStorage() else { continue }
            let photo = Photo(sortIndex: index, imageData: data)
            photo.car = car
            context.insert(photo)
        }
        try? context.save()
        onDone()
    }
}
