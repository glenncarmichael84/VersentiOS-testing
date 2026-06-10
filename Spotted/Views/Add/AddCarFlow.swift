import SwiftUI
import PhotosUI
import UIKit

/// Coordinates the add flow: capture a photo (native camera, with a photo
/// library fallback when no camera is available), then the details form.
struct AddCarFlow: View {
    @Environment(\.dismiss) private var dismiss
    @State private var stage: Stage = .capture
    @State private var capturedImage: UIImage?

    enum Stage { case capture, details }

    var body: some View {
        switch stage {
        case .capture:
            captureStage
        case .details:
            if let capturedImage {
                NewCarView(images: [capturedImage]) { dismiss() }
            } else {
                Color.clear.onAppear { dismiss() }
            }
        }
    }

    @ViewBuilder
    private var captureStage: some View {
        if CameraPicker.isAvailable {
            CameraPicker { image in
                capturedImage = image
                stage = .details
            } onCancel: {
                dismiss()
            }
            .ignoresSafeArea()
        } else {
            LibraryCaptureView { image in
                capturedImage = image
                stage = .details
            } onCancel: {
                dismiss()
            }
        }
    }
}

/// Photo-library capture used when the camera is unavailable (e.g. Simulator).
struct LibraryCaptureView: View {
    var onImage: (UIImage) -> Void
    var onCancel: () -> Void

    @State private var item: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 56))
                    .foregroundStyle(.secondary)
                Text("No camera is available here.\nChoose a photo to add a car.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                PhotosPicker(selection: $item, matching: .images) {
                    Label("Choose Photo", systemImage: "photo.on.rectangle")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("Add Car")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onCancel() }
                }
            }
            .onChange(of: item) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        onImage(image)
                    }
                }
            }
        }
    }
}
