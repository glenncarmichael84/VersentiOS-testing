import SwiftUI
import PhotosUI
import Photos
import UIKit

/// The first step of adding a car: snap photos with the system camera and/or
/// pick several from the camera roll. The bottom-left thumbnail shows your most
/// recent photo and opens the library with multi-select.
struct CapturePickerView: View {
    var onContinue: ([UIImage]) -> Void
    var onCancel: () -> Void

    @State private var images: [UIImage] = []
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var showCamera = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                preview
                controlBar
            }
            .navigationTitle("Add a Car")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onCancel() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Next") { onContinue(images) }
                        .fontWeight(.semibold)
                        .disabled(images.isEmpty)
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
            .onChange(of: pickerItems) { _, items in
                Task { await load(items) }
            }
        }
    }

    @ViewBuilder
    private var preview: some View {
        if images.isEmpty {
            EmptyStateView(
                symbol: "camera.viewfinder",
                title: "Add photos",
                message: CameraPicker.isAvailable
                    ? "Tap the shutter to snap a car, or your recent photo to pick from the roll (you can choose several)."
                    : "Tap your recent photo to choose one or more from the library."
            )
        } else {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 10)], spacing: 10) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 116)
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(alignment: .topTrailing) {
                                Button {
                                    images.remove(at: index)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.white, .black.opacity(0.45))
                                        .padding(6)
                                }
                            }
                    }
                }
                .padding()
            }
        }
    }

    private var controlBar: some View {
        HStack {
            PhotosPicker(selection: $pickerItems, maxSelectionCount: 10, matching: .images) {
                RecentPhotoThumbnail()
            }
            .accessibilityLabel("Choose from camera roll")

            Spacer()

            if CameraPicker.isAvailable {
                Button {
                    showCamera = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.accentColor)
                            .frame(width: 68, height: 68)
                            .shadow(color: Color.accentColor.opacity(0.5), radius: 12)
                        Image(systemName: "camera.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                    }
                }
                .accessibilityLabel("Take photo")
            }

            Spacer()

            // Balance the layout against the thumbnail on the left.
            Color.clear.frame(width: 56, height: 56)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(.bar)
    }

    private func load(_ items: [PhotosPickerItem]) async {
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                images.append(image)
            }
        }
        pickerItems = []
    }
}

/// Shows the most recent photo from the library as a small rounded thumbnail,
/// falling back to a generic icon when there's no access or no photos.
struct RecentPhotoThumbnail: View {
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(.ultraThinMaterial)
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(.white.opacity(0.6), lineWidth: 1)
        )
        .task { await loadLatest() }
    }

    private func loadLatest() async {
        var status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if status == .notDetermined {
            status = await withCheckedContinuation { continuation in
                PHPhotoLibrary.requestAuthorization(for: .readWrite) { continuation.resume(returning: $0) }
            }
        }
        guard status == .authorized || status == .limited else { return }

        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        options.fetchLimit = 1
        guard let asset = PHAsset.fetchAssets(with: .image, options: options).firstObject else { return }

        let requestOptions = PHImageRequestOptions()
        requestOptions.deliveryMode = .highQualityFormat
        requestOptions.isNetworkAccessAllowed = true

        let loaded: UIImage? = await withCheckedContinuation { continuation in
            PHImageManager.default().requestImage(
                for: asset,
                targetSize: CGSize(width: 120, height: 120),
                contentMode: .aspectFill,
                options: requestOptions
            ) { result, _ in
                continuation.resume(returning: result)
            }
        }
        if let loaded { image = loaded }
    }
}
