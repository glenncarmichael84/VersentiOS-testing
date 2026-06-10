import SwiftUI
import UIKit

/// Coordinates the add flow: capture/select photos, then the details form.
struct AddCarFlow: View {
    @Environment(\.dismiss) private var dismiss
    @State private var stage: Stage = .capture
    @State private var images: [UIImage] = []

    enum Stage { case capture, details }

    var body: some View {
        switch stage {
        case .capture:
            CapturePickerView(
                onContinue: { captured in
                    images = captured
                    stage = .details
                },
                onCancel: { dismiss() }
            )
        case .details:
            NewCarView(images: images) { dismiss() }
        }
    }
}
