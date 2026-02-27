import SwiftUI
import PhotosUI

struct PhotoPicker: UIViewControllerRepresentable {
    typealias UIViewControllerType = PHPickerViewController

    var onImageData: (Data) -> Void

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration()
        configuration.filter = .any(of: [.images, .videos])
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onImageData: onImageData)
    }

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        var onImageData: (Data) -> Void

        init(onImageData: @escaping (Data) -> Void) {
            self.onImageData = onImageData
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let itemProvider = results.first?.itemProvider else { return }
            if itemProvider.hasItemConformingToTypeIdentifier("public.image") {
                itemProvider.loadDataRepresentation(forTypeIdentifier: "public.image") { data, _ in
                    if let data {
                        DispatchQueue.main.async {
                            self.onImageData(data)
                        }
                    }
                }
            } else if itemProvider.hasItemConformingToTypeIdentifier("public.movie") {
                itemProvider.loadFileRepresentation(forTypeIdentifier: "public.movie") { url, _ in
                    guard let url, let data = try? Data(contentsOf: url) else { return }
                    DispatchQueue.main.async {
                        self.onImageData(data)
                    }
                }
            }
        }
    }
}

