import SwiftUI
import SwiftData
import PhotosUI
import UIKit

/// Edits an existing car. Photo changes apply directly to the model objects;
/// text fields are written back on Save.
struct EditCarView: View {
    @Bindable var car: Car
    var onDone: () -> Void

    @Environment(\.modelContext) private var context

    @State private var make: String
    @State private var model: String
    @State private var year: Int?
    @State private var locationText: String
    @State private var latitude: Double?
    @State private var longitude: Double?
    @State private var notes: String

    @State private var addItems: [PhotosPickerItem] = []
    @State private var showCamera = false

    private let locationManager = LocationManager()

    init(car: Car, onDone: @escaping () -> Void) {
        self._car = Bindable(wrappedValue: car)
        self.onDone = onDone
        _make = State(initialValue: car.make ?? "")
        _model = State(initialValue: car.model ?? "")
        _year = State(initialValue: car.year)
        _locationText = State(initialValue: car.locationText ?? "")
        _latitude = State(initialValue: car.latitude)
        _longitude = State(initialValue: car.longitude)
        _notes = State(initialValue: car.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                photosSection
                VehicleFieldsSection(
                    make: $make, model: $model, year: $year,
                    locationText: $locationText, latitude: $latitude, longitude: $longitude,
                    notes: $notes, locationManager: locationManager
                )
            }
            .navigationTitle("Edit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onDone() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { image in
                    addPhoto(image)
                    showCamera = false
                } onCancel: {
                    showCamera = false
                }
                .ignoresSafeArea()
            }
            .onChange(of: addItems) { _, items in
                Task { await loadAdded(items) }
            }
        }
    }

    private var photosSection: some View {
        Section("Photos") {
            if !car.orderedPhotos.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(car.orderedPhotos) { photo in
                            if let data = photo.imageData, let image = UIImage(data: data) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 96, height: 96)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(alignment: .topTrailing) {
                                        Button {
                                            delete(photo)
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundStyle(.white, .black.opacity(0.45))
                                                .padding(4)
                                        }
                                    }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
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

    private func delete(_ photo: Photo) {
        context.delete(photo)
    }

    private func addPhoto(_ image: UIImage) {
        guard let data = image.jpegForStorage() else { return }
        let nextIndex = (car.orderedPhotos.last?.sortIndex ?? -1) + 1
        let photo = Photo(sortIndex: nextIndex, imageData: data)
        photo.car = car
        context.insert(photo)
    }

    private func loadAdded(_ items: [PhotosPickerItem]) async {
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                addPhoto(image)
            }
        }
        addItems = []
    }

    private func save() {
        car.make = make.isEmpty ? nil : make
        car.model = model.isEmpty ? nil : model
        car.year = year
        car.locationText = locationText.isEmpty ? nil : locationText
        car.latitude = latitude
        car.longitude = longitude
        car.notes = notes.isEmpty ? nil : notes
        try? context.save()
        onDone()
    }
}
